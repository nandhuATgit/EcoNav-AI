
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

class OfflineSearchService {
  static final OfflineSearchService instance =
      OfflineSearchService._internal();

  OfflineSearchService._internal();

  Database? _database;

  static const String _assetPath =
      'assets/offline/database/kerala_places_search.db';

  /// Copies the bundled database to app storage and opens it.
  Future<void> initialize() async {
    if (_database != null) return;

    final directory = await getApplicationSupportDirectory();

    final databaseFile = File(
      '${directory.path}/kerala_places_search.db',
    );

    if (!await databaseFile.exists()) {
      final data = await rootBundle.load(_assetPath);

      await databaseFile.parent.create(recursive: true);

      await databaseFile.writeAsBytes(
        data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        ),
        flush: true,
      );
    }

    _database = sqlite3.open(databaseFile.path);
  }

  /// Searches Kerala places using the FTS5 index.
  List<Map<String, Object?>> search(
    String query, {
    int limit = 20,
  }) {
    if (_database == null) {
      throw StateError(
        'OfflineSearchService is not initialized.',
      );
    }

    final text = query.trim();

    if (text.isEmpty) return [];

    // Search the complete phrase and allow a prefix
    // on the last word for autocomplete.
    final escaped = text.replaceAll('"', '""');
    final matchQuery = '"$escaped"*';

    final results = _database!.select(
      '''
      SELECT
        p.id,
        p.osm_id,
        p.osm_type,
        p.name,
        p.name_ml,
        p.name_en,
        p.category,
        p.subcategory,
        p.address,
        p.district,
        p.postcode,
        p.phone,
        p.latitude,
        p.longitude,
        bm25(
          places_fts,
          8.0, 5.0, 5.0, 4.0, 2.0, 1.0, 1.0
        ) AS relevance
      FROM places_fts
      JOIN places_search p
        ON p.id = places_fts.rowid
      WHERE places_fts MATCH ?
      ORDER BY relevance ASC
      LIMIT ?
      ''',
      [matchQuery, limit],
    );

    return results.map((row) {
      return <String, Object?>{
        'id': row['id'],
        'osm_id': row['osm_id'],
        'osm_type': row['osm_type'],
        'name': row['name'],
        'name_ml': row['name_ml'],
        'name_en': row['name_en'],
        'category': row['category'],
        'subcategory': row['subcategory'],
        'address': row['address'],
        'district': row['district'],
        'postcode': row['postcode'],
        'phone': row['phone'],
        'latitude': row['latitude'],
        'longitude': row['longitude'],
      };
    }).toList();
  }

  /// Closes the database connection.
  void close() {
    _database?.close();
    _database = null;
  }
}
