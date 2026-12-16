
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sqlite3/sqlite3.dart';

class OfflineRoutingService {
  OfflineRoutingService._();

  static final OfflineRoutingService instance =
      OfflineRoutingService._();

  static const MethodChannel _channel =
      MethodChannel('econav_ai/offline_database');

  static const int expectedSize = 522964992;

  Database? _database;
  String? _databasePath;

  bool get isOpen => _database != null;

  String get databasePath {
    if (_databasePath == null) {
      throw StateError('Routing database is not initialized.');
    }
    return _databasePath!;
  }

  Future<Database> initialize() async {
    if (_database != null) {
      return _database!;
    }

    final result = await _channel.invokeMapMethod<String, dynamic>(
      'extractRoutingDatabase',
    );

    if (result == null || result['path'] == null) {
      throw Exception(
        'Android did not return the routing database path.',
      );
    }

    final path = result['path'] as String;
    final file = File(path);

    if (!await file.exists()) {
      throw Exception('Routing database file was not created.');
    }

    final size = await file.length();

    if (size != expectedSize) {
      throw Exception(
        'Incorrect routing database size: $size bytes. '
        'Expected: $expectedSize bytes.',
      );
    }

    _database = sqlite3.open(path);
    _databasePath = path;

    return _database!;
  }

  Database get database {
    if (_database == null) {
      throw StateError(
        'Offline routing database is not initialized.',
      );
    }
    return _database!;
  }

  void close() {
    _database?.close();
    _database = null;
    _databasePath = null;
  }
}
