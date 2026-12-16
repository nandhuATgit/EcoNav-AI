
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

/// Runs route calculation in a background isolate.
class OfflineRouteEngine {
  OfflineRouteEngine._();

  static final OfflineRouteEngine instance = OfflineRouteEngine._();

  Future<Map<String, dynamic>> calculateRoute({
    required String databasePath,
    required double startLongitude,
    required double startLatitude,
    required double destinationLongitude,
    required double destinationLatitude,
    required String mode,
  }) async {
    if (mode != 'walk' && mode != 'drive') {
      throw ArgumentError('Mode must be "walk" or "drive".');
    }

    return compute(
      _routeWorker,
      <String, Object?>{
        'databasePath': databasePath,
        'startLongitude': startLongitude,
        'startLatitude': startLatitude,
        'destinationLongitude': destinationLongitude,
        'destinationLatitude': destinationLatitude,
        'mode': mode,
      },
    );
  }
}

class _Coordinate {
  const _Coordinate(this.longitude, this.latitude);

  final double longitude;
  final double latitude;
}

class _RouteState {
  const _RouteState(this.node, this.incomingWay);

  final int node;
  final int incomingWay;

  @override
  bool operator ==(Object other) =>
      other is _RouteState &&
      node == other.node &&
      incomingWay == other.incomingWay;

  @override
  int get hashCode => Object.hash(node, incomingWay);
}

class _Previous {
  const _Previous({
    required this.state,
    required this.geometry,
    required this.reversed,
  });

  final _RouteState state;
  final String geometry;
  final bool reversed;
}

class _QueueEntry {
  const _QueueEntry(this.state, this.priority, this.cost);

  final _RouteState state;
  final double priority;
  final double cost;
}

/// A small binary min-heap, avoiding a dependency on another package.
class _MinHeap {
  final List<_QueueEntry> _items = [];

  bool get isNotEmpty => _items.isNotEmpty;

  void add(_QueueEntry entry) {
    _items.add(entry);

    var index = _items.length - 1;

    while (index > 0) {
      final parent = (index - 1) ~/ 2;

      if (_items[parent].priority <= _items[index].priority) {
        break;
      }

      final temporary = _items[parent];
      _items[parent] = _items[index];
      _items[index] = temporary;

      index = parent;
    }
  }

  _QueueEntry removeFirst() {
    final first = _items.first;
    final last = _items.removeLast();

    if (_items.isEmpty) return first;

    _items[0] = last;

    var index = 0;

    while (true) {
      final left = index * 2 + 1;
      final right = left + 1;
      var smallest = index;

      if (left < _items.length &&
          _items[left].priority < _items[smallest].priority) {
        smallest = left;
      }

      if (right < _items.length &&
          _items[right].priority < _items[smallest].priority) {
        smallest = right;
      }

      if (smallest == index) break;

      final temporary = _items[index];
      _items[index] = _items[smallest];
      _items[smallest] = temporary;

      index = smallest;
    }

    return first;
  }
}

Map<String, dynamic> _routeWorker(Map<String, Object?> request) {
  final databasePath = request['databasePath']! as String;
  final mode = request['mode']! as String;

  final start = _Coordinate(
    (request['startLongitude']! as num).toDouble(),
    (request['startLatitude']! as num).toDouble(),
  );

  final destination = _Coordinate(
    (request['destinationLongitude']! as num).toDouble(),
    (request['destinationLatitude']! as num).toDouble(),
  );

  final database = sqlite3.open(
    databasePath,
    mode: OpenMode.readOnly,
  );

  try {
    return _calculateAStar(
      database: database,
      start: start,
      destination: destination,
      mode: mode,
    );
  } finally {
    database.close();
  }
}

Map<String, dynamic> _calculateAStar({
  required Database database,
  required _Coordinate start,
  required _Coordinate destination,
  required String mode,
}) {
  final edgeTable = mode == 'walk' ? 'walk_edges' : 'drive_edges';
  final nodeFlag = mode == 'walk' ? 'walk_node' : 'drive_node';

  final coordinateCache = <int, _Coordinate>{};

  final startNode = _findNearestNode(
    database,
    start,
    nodeFlag,
  );

  final destinationNode = _findNearestNode(
    database,
    destination,
    nodeFlag,
  );

  if (startNode == null || destinationNode == null) {
    throw Exception(
      'Could not find a nearby routable road for the selected location.',
    );
  }

  coordinateCache[startNode.node] = startNode.coordinate;
  coordinateCache[destinationNode.node] = destinationNode.coordinate;

  final restrictions = <String, Set<int>>{};

  if (mode == 'drive') {
    final rows = database.select('''
      SELECT from_way, via_node, to_way
      FROM drive_via_node_restrictions
    ''');

    for (final row in rows) {
      final fromWay = (row['from_way'] as num).toInt();
      final viaNode = (row['via_node'] as num).toInt();
      final toWay = (row['to_way'] as num).toInt();

      final key = '${viaNode}_$fromWay';
      restrictions.putIfAbsent(key, () => <int>{}).add(toWay);
    }
  }

  final forwardQuery = database.prepare('''
    SELECT way_id, end_node, distance_m, geometry
    FROM $edgeTable
    WHERE start_node = ? AND direction IN (0, 1)
  ''');

  final reverseQuery = database.prepare('''
    SELECT way_id, start_node, distance_m, geometry
    FROM $edgeTable
    WHERE end_node = ? AND direction IN (0, -1)
  ''');

  final coordinateQuery = database.prepare('''
    SELECT lon, lat
    FROM routing_node_coords
    WHERE node_id = ?
  ''');

  try {
    final initialState = _RouteState(startNode.node, 0);

    final bestCost = <_RouteState, double>{
      initialState: 0,
    };

    final previous = <_RouteState, _Previous>{};

    final queue = _MinHeap();

    queue.add(
      _QueueEntry(
        initialState,
        _distance(start, destination),
        0,
      ),
    );

    var expandedStates = 0;
    _RouteState? finalState;

    _Coordinate coordinateFor(int node) {
      final cached = coordinateCache[node];
      if (cached != null) return cached;

      final rows = coordinateQuery.select([node]);

      if (rows.isEmpty) {
        throw Exception('Missing coordinates for routing node $node.');
      }

      final coordinate = _Coordinate(
        (rows.first['lon'] as num).toDouble(),
        (rows.first['lat'] as num).toDouble(),
      );

      coordinateCache[node] = coordinate;
      return coordinate;
    }

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      final state = current.state;

      final knownCost = bestCost[state];

      if (knownCost == null || current.cost > knownCost) {
        continue;
      }

      if (state.node == destinationNode.node) {
        finalState = state;
        break;
      }

      expandedStates++;

      final forbiddenWays =
          restrictions['${state.node}_${state.incomingWay}'] ??
              const <int>{};

      void processEdges(
        ResultSet edges, {
        required bool reversed,
      }) {
        for (final edge in edges) {
          final wayId = (edge['way_id'] as num).toInt();

          if (forbiddenWays.contains(wayId)) {
            continue;
          }

          final nextNode = (edge[reversed ? 'start_node' : 'end_node']
                  as num)
              .toInt();

          final distance = (edge['distance_m'] as num).toDouble();

          if (distance <= 0) continue;

          final nextState = _RouteState(nextNode, wayId);
          final newCost = knownCost + distance;

          final oldCost = bestCost[nextState];

          if (oldCost != null && newCost >= oldCost) {
            continue;
          }

          final nextCoordinate = coordinateFor(nextNode);

          bestCost[nextState] = newCost;

          previous[nextState] = _Previous(
            state: state,
            geometry: edge['geometry'] as String,
            reversed: reversed,
          );

          final estimate = newCost +
              _distance(nextCoordinate, destinationNode.coordinate);

          queue.add(
            _QueueEntry(nextState, estimate, newCost),
          );
        }
      }

      processEdges(
        forwardQuery.select([state.node]),
        reversed: false,
      );

      processEdges(
        reverseQuery.select([state.node]),
        reversed: true,
      );
    }

    if (finalState == null) {
      throw Exception(
        'No route found between the selected locations.',
      );
    }

    // Reconstruct the route from the predecessor records.
    final routeSegments = <_Previous>[];
    var currentState = finalState;

    while (currentState != initialState) {
      final step = previous[currentState];

      if (step == null) {
        throw Exception('Route reconstruction failed.');
      }

      routeSegments.add(step);
      currentState = step.state;
    }

    final coordinates = <List<double>>[];

    for (final segment in routeSegments.reversed) {
      final decoded = jsonDecode(segment.geometry);

      if (decoded is! List) {
        throw Exception('Invalid route geometry in database.');
      }

      final points = decoded.map<List<double>>((point) {
        if (point is! List || point.length < 2) {
          throw Exception('Invalid coordinate in route geometry.');
        }

        return [
          (point[0] as num).toDouble(),
          (point[1] as num).toDouble(),
        ];
      }).toList();

      if (segment.reversed) {
        final reversedPoints = points.reversed.toList();
        points
          ..clear()
          ..addAll(reversedPoints);
      }

      if (points.isEmpty) continue;

      if (coordinates.isNotEmpty &&
          coordinates.last[0] == points.first[0] &&
          coordinates.last[1] == points.first[1]) {
        points.removeAt(0);
      }

      coordinates.addAll(points);
    }

    return {
      'success': true,
      'mode': mode,
      'distanceMeters': bestCost[finalState]!,
      'coordinates': coordinates,
      'edgeCount': routeSegments.length,
      'expandedStates': expandedStates,
      'startNode': startNode.node,
      'destinationNode': destinationNode.node,
      'startSnapDistance': startNode.distance,
      'destinationSnapDistance': destinationNode.distance,
    };
  } finally {
    forwardQuery.close();
reverseQuery.close();
coordinateQuery.close();
  }
}

class _NearestNode {
  const _NearestNode({
    required this.node,
    required this.coordinate,
    required this.distance,
  });

  final int node;
  final _Coordinate coordinate;
  final double distance;
}

_NearestNode? _findNearestNode(
  Database database,
  _Coordinate target,
  String modeFlag,
) {
  const radii = [0.01, 0.02, 0.05, 0.10];

  for (final radius in radii) {
    final longitudeRadius =
        radius / max(cos(target.latitude * pi / 180), 0.1);

    final rows = database.select('''
      SELECT
        c.node_id,
        c.lon,
        c.lat
      FROM routing_node_rtree r
      JOIN routing_node_coords c ON c.node_id = r.node_id
      WHERE
        r.min_lon <= ? AND r.max_lon >= ?
        AND r.min_lat <= ? AND r.max_lat >= ?
        AND c.$modeFlag = 1
    ''', [
      target.longitude + longitudeRadius,
      target.longitude - longitudeRadius,
      target.latitude + radius,
      target.latitude - radius,
    ]);

    _NearestNode? nearest;

    for (final row in rows) {
      final node = (row['node_id'] as num).toInt();

      final coordinate = _Coordinate(
        (row['lon'] as num).toDouble(),
        (row['lat'] as num).toDouble(),
      );

      final distance = _distance(target, coordinate);

      if (nearest == null || distance < nearest.distance) {
        nearest = _NearestNode(
          node: node,
          coordinate: coordinate,
          distance: distance,
        );
      }
    }

    if (nearest != null) return nearest;
  }

  return null;
}

double _distance(_Coordinate a, _Coordinate b) {
  const earthRadius = 6371000.0;

  final latitude1 = a.latitude * pi / 180;
  final latitude2 = b.latitude * pi / 180;

  final latitudeDifference = (b.latitude - a.latitude) * pi / 180;
  final longitudeDifference = (b.longitude - a.longitude) * pi / 180;

  final value = pow(sin(latitudeDifference / 2), 2) +
      cos(latitude1) *
          cos(latitude2) *
          pow(sin(longitudeDifference / 2), 2);

  return earthRadius * 2 * atan2(sqrt(value), sqrt(1 - value));
}
