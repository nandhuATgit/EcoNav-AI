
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
      version: 1,
      onCreate: _createDB,
    );
  }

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
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE authorized_users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id TEXT NOT NULL UNIQUE,
        pin_hash TEXT NOT NULL,
        is_active INTEGER DEFAULT 1
      )
    ''');
  }
    // Insert a new resource
  Future<int> insertResource(Map<String, dynamic> resource) async {
    final db = await database;

    return await db.insert(
      'resources',
      resource,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all resources
  Future<List<Map<String, dynamic>>> getAllResources() async {
    final db = await database;

    return await db.query('resources');
  }

  // Update an existing resource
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

  // Delete a resource
  Future<int> deleteResource(int id) async {
    final db = await database;

    return await db.delete(
      'resources',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
