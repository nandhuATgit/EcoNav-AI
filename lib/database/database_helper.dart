
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('econav_resources.db');

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Create database tables for a fresh installation.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE resources (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        location TEXT NOT NULL,
        capacity INTEGER,
        occupancy INTEGER DEFAULT 0,
        verified INTEGER DEFAULT 0,
        updated_by TEXT,
        updated_at TEXT,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE authorized_users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id TEXT NOT NULL UNIQUE,
        pin_hash TEXT NOT NULL,
        is_active INTEGER DEFAULT 0,
        full_name TEXT NOT NULL,
        organization TEXT NOT NULL,
        registration_status TEXT DEFAULT 'pending',
        registered_at TEXT
      )
    ''');

    await _createCoordinationTable(db);
    await _createMessagesTable(db);
  }

  // Create resource coordination table.
  Future<void> _createCoordinationTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS coordination_updates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        resource_id INTEGER,
        resource_name TEXT NOT NULL,
        status TEXT NOT NULL,
        message TEXT,
        updated_by TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  // Create emergency messages table.
  Future<void> _createMessagesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender_id TEXT NOT NULL,
        receiver_id TEXT NOT NULL,
        message TEXT NOT NULL,
        sent_at TEXT NOT NULL
      )
    ''');
  }

  // Upgrade existing databases safely.
  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Check existing resource columns.
    final resourceColumns = await db.rawQuery(
      'PRAGMA table_info(resources)',
    );

    final resourceColumnNames = resourceColumns
        .map((column) => column['name'] as String)
        .toSet();

    if (!resourceColumnNames.contains('latitude')) {
      await db.execute(
        'ALTER TABLE resources ADD COLUMN latitude REAL',
      );
    }

    if (!resourceColumnNames.contains('longitude')) {
      await db.execute(
        'ALTER TABLE resources ADD COLUMN longitude REAL',
      );
    }

    // Check existing authorized user columns.
    final userColumns = await db.rawQuery(
      'PRAGMA table_info(authorized_users)',
    );

    final userColumnNames = userColumns
        .map((column) => column['name'] as String)
        .toSet();

    if (!userColumnNames.contains('full_name')) {
      await db.execute(
        "ALTER TABLE authorized_users ADD COLUMN full_name TEXT NOT NULL DEFAULT ''",
      );
    }

    if (!userColumnNames.contains('organization')) {
      await db.execute(
        "ALTER TABLE authorized_users ADD COLUMN organization TEXT NOT NULL DEFAULT ''",
      );
    }

    if (!userColumnNames.contains('registration_status')) {
      await db.execute(
        "ALTER TABLE authorized_users ADD COLUMN registration_status TEXT DEFAULT 'pending'",
      );
    }

    if (!userColumnNames.contains('registered_at')) {
      await db.execute(
        'ALTER TABLE authorized_users ADD COLUMN registered_at TEXT',
      );
    }

    // Version 5: Coordination table.
    if (oldVersion < 5) {
      await _createCoordinationTable(db);
    }

    // Version 6: Emergency messages table.
    if (oldVersion < 6) {
      await _createMessagesTable(db);
    }
  }

  // Insert a new resource.
  Future<int> insertResource(
    Map<String, dynamic> resource,
  ) async {
    final db = await database;

    return await db.insert(
      'resources',
      resource,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all resources.
  Future<List<Map<String, dynamic>>> getAllResources() async {
    final db = await database;

    return await db.query('resources');
  }

  // Update an existing resource.
  Future<int> updateResource(
    int id,
    Map<String, dynamic> resource,
  ) async {
    final db = await database;

    return await db.update(
      'resources',
      resource,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete a resource.
  Future<int> deleteResource(int id) async {
    final db = await database;

    return await db.delete(
      'resources',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Approve a resource.
  Future<int> verifyResource(int resourceId) async {
    final db = await database;

    return await db.update(
      'resources',
      {'verified': 1},
      where: 'id = ?',
      whereArgs: [resourceId],
    );
  }

  // Reject and remove a resource.
  Future<int> rejectResource(int resourceId) async {
    final db = await database;

    return await db.delete(
      'resources',
      where: 'id = ?',
      whereArgs: [resourceId],
    );
  }

  // Register a new rescue team member.
  Future<int> registerUser({
    required String fullName,
    required String memberId,
    required String organization,
    required String pin,
  }) async {
    final db = await database;

    final random = Random.secure();

    final salt = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    final algorithm = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 100000,
      bits: 256,
    );

    final secretKey = await algorithm.deriveKey(
      secretKey: SecretKey(pin.codeUnits),
      nonce: salt,
    );

    final hash = await secretKey.extractBytes();

    final storedHash = '${salt.join(',')}:${hash.join(',')}';

    return await db.insert(
      'authorized_users',
      {
        'member_id': memberId.trim(),
        'pin_hash': storedHash,
        'full_name': fullName.trim(),
        'organization': organization.trim(),
        'registration_status': 'pending',
        'is_active': 0,
        'registered_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get all registered users.
  Future<List<Map<String, dynamic>>> getAllRegisteredUsers() async {
    final db = await database;

    return await db.query(
      'authorized_users',
      columns: [
        'id',
        'member_id',
        'full_name',
        'organization',
        'registration_status',
        'is_active',
        'registered_at',
      ],
      orderBy: 'registered_at DESC',
    );
  }

  // Approve a rescue member.
  Future<int> approveUser(int userId) async {
    final db = await database;

    return await db.update(
      'authorized_users',
      {
        'registration_status': 'approved',
        'is_active': 1,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Reject a rescue member.
  Future<int> rejectUser(int userId) async {
    final db = await database;

    return await db.update(
      'authorized_users',
      {
        'registration_status': 'rejected',
        'is_active': 0,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // Login an approved rescue member.
  Future<Map<String, dynamic>?> loginUser({
    required String memberId,
    required String pin,
  }) async {
    final db = await database;

    final results = await db.query(
      'authorized_users',
      where: 'member_id = ?',
      whereArgs: [memberId.trim()],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    final user = results.first;

    if (user['registration_status'] != 'approved' ||
        user['is_active'] != 1) {
      return null;
    }

    final storedHash = user['pin_hash'] as String;
    final parts = storedHash.split(':');

    if (parts.length != 2) {
      return null;
    }

    final salt = parts[0]
        .split(',')
        .map((value) => int.parse(value))
        .toList();

    final expectedHash = parts[1]
        .split(',')
        .map((value) => int.parse(value))
        .toList();

    final algorithm = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 100000,
      bits: 256,
    );

    final secretKey = await algorithm.deriveKey(
      secretKey: SecretKey(pin.codeUnits),
      nonce: salt,
    );

    final actualHash = await secretKey.extractBytes();

    if (actualHash.length != expectedHash.length) {
      return null;
    }

    for (int i = 0; i < actualHash.length; i++) {
      if (actualHash[i] != expectedHash[i]) {
        return null;
      }
    }

    return {
      'id': user['id'],
      'member_id': user['member_id'],
      'full_name': user['full_name'],
      'organization': user['organization'],
      'registration_status': user['registration_status'],
    };
  }

  // Add a resource coordination update.
  Future<int> insertCoordinationUpdate({
    required int resourceId,
    required String resourceName,
    required String status,
    required String updatedBy,
    String? message,
  }) async {
    final db = await database;

    return await db.insert(
      'coordination_updates',
      {
        'resource_id': resourceId,
        'resource_name': resourceName,
        'status': status,
        'message': message,
        'updated_by': updatedBy,
        'updated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  // Get all coordination updates.
  Future<List<Map<String, dynamic>>>
      getAllCoordinationUpdates() async {
    final db = await database;

    return await db.query(
      'coordination_updates',
      orderBy: 'updated_at DESC',
    );
  }

  // Get coordination updates for one resource.
  Future<List<Map<String, dynamic>>>
      getResourceCoordinationUpdates(int resourceId) async {
    final db = await database;

    return await db.query(
      'coordination_updates',
      where: 'resource_id = ?',
      whereArgs: [resourceId],
      orderBy: 'updated_at DESC',
    );
  }

  // Delete a coordination update.
  Future<int> deleteCoordinationUpdate(int updateId) async {
    final db = await database;

    return await db.delete(
      'coordination_updates',
      where: 'id = ?',
      whereArgs: [updateId],
    );
  }

  // Send a message to another rescue team member.
  Future<int> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    final db = await database;

    return await db.insert(
      'messages',
      {
        'sender_id': senderId,
        'receiver_id': receiverId,
        'message': message,
        'sent_at': DateTime.now().toIso8601String(),
      },
    );
  }

  // Get messages exchanged between two members.
  Future<List<Map<String, dynamic>>> getMessagesBetweenMembers({
    required String memberId1,
    required String memberId2,
  }) async {
    final db = await database;

    return await db.query(
      'messages',
      where: '''
        (sender_id = ? AND receiver_id = ?)
        OR
        (sender_id = ? AND receiver_id = ?)
      ''',
      whereArgs: [
        memberId1,
        memberId2,
        memberId2,
        memberId1,
      ],
      orderBy: 'sent_at ASC',
    );
  }

  // Get all messages received by a member.
  Future<List<Map<String, dynamic>>> getReceivedMessages(
    String memberId,
  ) async {
    final db = await database;

    return await db.query(
      'messages',
      where: 'receiver_id = ?',
      whereArgs: [memberId],
      orderBy: 'sent_at DESC',
    );
  }

  // Delete a message.
  Future<int> deleteMessage(int messageId) async {
    final db = await database;

    return await db.delete(
      'messages',
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }
}
