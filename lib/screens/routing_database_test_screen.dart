
import 'dart:io';


import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' hide Row;

import '../services/offline_routing_service.dart';
import '../services/offline_route_engine.dart';
import 'package:flutter/foundation.dart' show compute;


Map<String, String> inspectRoutingDatabase(String databasePath) {
  final db = sqlite3.open(databasePath);

  try {
    final integrity = db.select('PRAGMA integrity_check');

    final tables = db.select(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' ORDER BY name",
    );

    final tableNames = [
      'drive_edges',
      'walk_edges',
      'routing_node_coords',
      'routing_node_rtree',
      'drive_via_node_restrictions',
    ];

    final schema = <String>[];
    final counts = <String>[];

    for (final table in tableNames) {
      final columns = db.select('PRAGMA table_info("$table")');

      schema.add(
        '$table:\n${columns.map((row) =>
          '${row['name']} (${row['type']})'
        ).join(', ')}',
      );

      final count = db.select(
        'SELECT COUNT(*) AS total FROM "$table"',
      ).first['total'];

      counts.add('$table: $count records');
    }
    
    
    final indexInfo = db.select(
      "SELECT name, tbl_name, sql "
      "FROM sqlite_master "
      "WHERE type = 'index' "
      "AND tbl_name IN "
      "('drive_edges', 'walk_edges', 'routing_node_coords') "
      "ORDER BY tbl_name, name",
    );

    final driveSamples = db.select(
      'SELECT * FROM drive_edges LIMIT 5',
    );

    final walkSamples = db.select(
      'SELECT * FROM walk_edges LIMIT 5',
    );

    final coordinateSamples = db.select(
      'SELECT * FROM routing_node_coords LIMIT 5',
    );
    
    final driveDirections = db.select(
  'SELECT direction, COUNT(*) AS total '
  'FROM drive_edges GROUP BY direction ORDER BY direction',
);

final walkDirections = db.select(
  'SELECT direction, COUNT(*) AS total '
  'FROM walk_edges GROUP BY direction ORDER BY direction',
);

final nonZeroDriveSamples = db.select(
  'SELECT edge_id, way_id, start_node, end_node, '
  'distance_m, direction, geometry '
  'FROM drive_edges WHERE direction != 0 LIMIT 5',
);
final reverseDirectionSamples = db.select(
  'SELECT e.edge_id, e.way_id, e.start_node, e.end_node, '
  'e.distance_m, e.direction, e.geometry, '
  's.lon AS start_lon, s.lat AS start_lat, '
  't.lon AS end_lon, t.lat AS end_lat '
  'FROM drive_edges e '
  'LEFT JOIN routing_node_coords s '
  'ON s.node_id = e.start_node '
  'LEFT JOIN routing_node_coords t '
  'ON t.node_id = e.end_node '
  'WHERE e.direction = -1 LIMIT 5',
);

final restrictionSamples = db.select(
  'SELECT * FROM drive_via_node_restrictions LIMIT 15',
);

    String formatRows(List<dynamic> rows) {
  return rows.map((row) {
    return row.values?.join(' | ') ?? '';
  }).join('\n');
}

    final indexes = indexInfo.map((row) =>
      '${row['tbl_name']} | ${row['name']} | ${row['sql']}'
    ).join('\n');

    final samples =
    'DRIVING EDGES:\n${formatRows(driveSamples)}\n\n'
    'WALKING EDGES:\n${formatRows(walkSamples)}\n\n'
    'NODE COORDINATES:\n${formatRows(coordinateSamples)}\n\n'
    'NON-ZERO DRIVING DIRECTIONS:\n'
    '${formatRows(nonZeroDriveSamples)}\n\n'
    'DRIVING RESTRICTIONS:\n'
    '${formatRows(restrictionSamples)}\n\n'
    'REVERSE DIRECTION EDGES:\n'
    '${formatRows(reverseDirectionSamples)}';

final directions =
    'DRIVING:\n${formatRows(driveDirections)}\n\n'
    'WALKING:\n${formatRows(walkDirections)}';


    return {
      'integrity': integrity
          .map((row) => row.values.first.toString())
          .join('\n'),
      'tables': tables
          .map((row) => row['name'].toString())
          .join('\n'),
      'schema': schema.join('\n\n'),
      'counts': counts.join('\n'),
      'indexes': indexes,
      'samples': samples,
      'directions': directions,
    };
  } finally {
    db.close();
  }
}


class RoutingDatabaseTestScreen extends StatefulWidget {
  const RoutingDatabaseTestScreen({super.key});

  @override
  State<RoutingDatabaseTestScreen> createState() =>
      _RoutingDatabaseTestScreenState();
}

class _RoutingDatabaseTestScreenState
    extends State<RoutingDatabaseTestScreen> {
  static const int expectedSize = 522964992;

  bool _isRunning = false;
  String _status = 'Ready to test';
  String _details = '';

Future<void> _runRouteTest(String mode) async {
  if (_isRunning) return;

  setState(() {
    _isRunning = true;
    _status = 'Calculating ${mode == 'walk' ? 'walking' : 'driving'} route...';
    _details = 'Initializing offline routing database...';
  });

  final stopwatch = Stopwatch()..start();

  try {
    await OfflineRoutingService.instance.initialize();

    if (!mounted) return;

    final result = await OfflineRouteEngine.instance.calculateRoute(
      databasePath: OfflineRoutingService.instance.databasePath,
      startLongitude: 76.2144,
      startLatitude: 10.5276,
      destinationLongitude: 76.2918,
      destinationLatitude: 9.9685,
      mode: mode,
    );

    stopwatch.stop();

    final distance = (result['distanceMeters'] as num).toDouble();
    final coordinates = result['coordinates'] as List;

    if (!mounted) return;

    setState(() {
      _status = 'Route calculation successful';

      _details =
          'MODE: ${mode.toUpperCase()}\n\n'
          'START: Thrissur Swaraj Round\n'
          'START COORDINATES: 76.2144, 10.5276\n\n'
          'DESTINATION: Ernakulam\n'
          'DESTINATION COORDINATES: 76.2918, 9.9685\n\n'
          'ROUTE RESULTS\n'
          'Distance: ${(distance / 1000).toStringAsFixed(2)} km\n'
          'Route edges: ${result['edgeCount']}\n'
          'Geometry points: ${coordinates.length}\n'
          'Expanded A* states: ${result['expandedStates']}\n'
          'Start snap distance: '
          '${(result['startSnapDistance'] as num).toStringAsFixed(1)} m\n'
          'Destination snap distance: '
          '${(result['destinationSnapDistance'] as num).toStringAsFixed(1)} m\n'
          'Calculation time: ${stopwatch.elapsedMilliseconds} ms\n\n'
          'ROUTE ENGINE: PASS';
    });
  } catch (e) {
    stopwatch.stop();

    if (!mounted) return;

    setState(() {
      _status = 'Route calculation failed';
      _details = 'Error: $e\n\n'
          'Calculation time: ${stopwatch.elapsedMilliseconds} ms';
    });
  } finally {
    if (mounted) {
      setState(() {
        _isRunning = false;
      });
    }
  }
}


  Future<void> _runTest() async {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _status = 'Extracting routing database...';
      _details = '';
    });

    try {
      await OfflineRoutingService.instance.initialize();

      if (!mounted) return;

      final databasePath = OfflineRoutingService.instance.databasePath;
      final file = File(databasePath);
      final actualSize = await file.length();

      setState(() {
        _status = 'Extraction completed';
        _details =
            'Database path: $databasePath\n'
            'Database size: $actualSize bytes\n'
            'Expected size: $expectedSize bytes\n'
            'Size verification: '
            '${actualSize == expectedSize ? "PASS" : "FAIL"}\n'
            'SQLite connection: OPEN\n'
            'Running integrity check...';
      });

      final integrityResult = await compute(
  inspectRoutingDatabase,
  databasePath,
);

      if (!mounted) return;

      final integrity = integrityResult['integrity'] ?? 'Unknown';
      final tables = integrityResult['tables'] ?? 'No tables found';

      setState(() {
        _status = integrity == 'ok' &&
                actualSize == expectedSize
            ? 'Database verification successful'
            : 'Database verification failed';

        _details =
             'Database path: $databasePath\n'
    'Database size: $actualSize bytes\n'
    'Expected size: $expectedSize bytes\n'
    'Size verification: '
    '${actualSize == expectedSize ? "PASS" : "FAIL"}\n'
    'SQLite integrity: $integrity\n\n'
    'Database tables:\n$tables\n\n'
    'Record counts:\n${integrityResult['counts']}\n\n'
    'Database schema:\n${integrityResult['schema']}\n\n'
    'Indexes:\n${integrityResult['indexes']}\n\n'
    'Sample records:\n${integrityResult['samples']}\n\n'
    'Direction values and counts:\n${integrityResult['directions']}\n\n';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _status = 'Database test failed';
        _details = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isRunning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Routing Database Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.storage_rounded,
              size: 48,
              color: Color(0xFF19B6A0),
            ),
            const SizedBox(height: 16),

const SizedBox(height: 12),

Row(
  children: [
    Expanded(
      child: FilledButton.icon(
        onPressed: _isRunning
            ? null
            : () => _runRouteTest('walk'),
        icon: const Icon(Icons.directions_walk),
        label: const Text('Test Walking'),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: FilledButton.icon(
        onPressed: _isRunning
            ? null
            : () => _runRouteTest('drive'),
        icon: const Icon(Icons.directions_car),
        label: const Text('Test Driving'),
      ),
    ),
  ],
),

            const Text(
              'Kerala Offline Routing Database',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(_status),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isRunning ? null : _runTest,
                child: Text(
                  _isRunning
                      ? 'Testing...'
                      : 'Extract and Verify Database',
                ),
              ),
            ),
            if (_isRunning) ...[
              const SizedBox(height: 16),
              const Center(
                child: CircularProgressIndicator(),
              ),
            ],
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(_details),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
