
import 'package:material_ui/material_ui.dart';
import 'package:maplibre/maplibre.dart' hide Position;
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_geolocator/maplibre_geolocator.dart';

import 'package:econav_ai/services/offline_map_service.dart' as offline;
import 'package:econav_ai/services/offline_search_service.dart';
import 'package:econav_ai/services/offline_routing_service.dart';
import 'package:econav_ai/services/offline_route_engine.dart';


class MapsScreen extends StatefulWidget {
  final String? destinationName;
  final double? destinationLatitude;
  final double? destinationLongitude;

  const MapsScreen({
    super.key,
    this.destinationName,
    this.destinationLatitude,
    this.destinationLongitude,
  });

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  late Future<MapStyle> _offlineStyle;

  // Map controller
  MapController? _mapController;

  // Offline search
  final TextEditingController _searchController =
      TextEditingController();

  List<Map<String, Object?>> _searchResults = [];

  bool _searchReady = false;
  bool _showSearchResults = false;

  // Selected place
  Map<String, Object?>? _selectedPlace;
  // Offline route selection
Map<String, Object?>? _routeStart;
Map<String, Object?>? _routeDestination;

String _travelMode = 'walk';
bool _isCalculatingRoute = false;
bool _isRoutePanelExpanded = false;
Map<String, dynamic>? _routeResult;

  // GPS location stream
  Stream<UserLocation>? _locations;
  Position? _currentPosition;

  // Camera tracking state
  UserLocationTracking _tracking =
      UserLocationTracking.none;

  static const Color teal = Color(0xFF19B6A0);
  static const Color background = Color(0xFF0B1220);

  // Approximate centre of Kerala
  static const double keralaLatitude = 10.45;
  static const double keralaLongitude = 76.27;

  @override
  void initState() {
    super.initState();

    _offlineStyle = offline.OfflineMapService.loadKeralaStyle();

    if (widget.destinationName != null &&
    widget.destinationLatitude != null &&
    widget.destinationLongitude != null) {
  final destination = <String, Object?>{
    'name': widget.destinationName!,
    'latitude': widget.destinationLatitude!,
    'longitude': widget.destinationLongitude!,
  };

  _selectedPlace = destination;
  _routeDestination = Map<String, Object?>.from(destination);
  _isRoutePanelExpanded = true;
}

    _initializeLocation();
    _initializeSearch();
  }

  Future<void> _initializeSearch() async {
    try {
      await OfflineSearchService.instance.initialize();

      if (!mounted) return;

      setState(() {
        _searchReady = true;
      });
    } catch (e) {
      _showMessage('Offline search initialization failed: $e');
    }
  }

  void _searchPlaces(String query) {
    if (!_searchReady) return;

    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    try {
      final results =
          OfflineSearchService.instance.search(query, limit: 15);

      setState(() {
        _searchResults = results;
        _showSearchResults = true;
      });
    } catch (e) {
      _showMessage('Search failed: $e');
    }
  }

  
Future<void> _selectPlace(Map<String, Object?> place) async {
  final lat = (place['latitude'] as num?)?.toDouble();
  final lon = (place['longitude'] as num?)?.toDouble();

  if (lat == null || lon == null) {
    _showMessage('Coordinates unavailable for this place.');
    return;
  }

  final controller = _mapController;

  if (controller == null) {
    _showMessage('Map is not ready yet.');
    return;
  }

 FocusScope.of(context).unfocus();

setState(() {
  _selectedPlace = place;
  _showSearchResults = false;
  _isRoutePanelExpanded = true;
  _searchController.text = (place['name'] ?? '').toString();
});

  await controller.animateCamera(
    CameraUpdate.position(
      center: Geographic(lon: lon, lat: lat),
      zoom: 15,
    ),
  );
}

void _setRouteStartFromSelected() {
  if (_selectedPlace == null) return;

  setState(() {
    _routeStart = Map<String, Object?>.from(_selectedPlace!);
    _routeResult = null;
  });

  _showMessage('Start: ${_routeStart!['name']}');
}

void _setRouteDestinationFromSelected() {
  if (_selectedPlace == null) return;

  setState(() {
    _routeDestination = Map<String, Object?>.from(_selectedPlace!);
    _routeResult = null;
  });

  _showMessage('Destination: ${_routeDestination!['name']}');
}

void _setCurrentLocationAsStart() {
  final position = _currentPosition;

  if (position == null) {
    _showMessage('Current GPS location is not available yet.');
    return;
  }

  setState(() {
    _routeStart = {
      'name': 'My Current Location',
      'latitude': position.latitude,
      'longitude': position.longitude,
    };
    _routeResult = null;
  });

  _showMessage('Current GPS location set as start.');
}
Future<void> _changeTravelMode(String mode) async {
  if (_travelMode == mode) return;

  setState(() {
    _travelMode = mode;
    _routeResult = null;
  });

  if (_routeStart != null && _routeDestination != null) {
    await _calculateRoute();
  }
}
Future<void> _calculateRoute() async {
  if (_routeStart == null || _routeDestination == null) {
    _showMessage('Please select both start and destination.');
    return;
  }

  final startLatitude =
      (_routeStart!['latitude'] as num).toDouble();
  final startLongitude =
      (_routeStart!['longitude'] as num).toDouble();

  final destinationLatitude =
      (_routeDestination!['latitude'] as num).toDouble();
  final destinationLongitude =
      (_routeDestination!['longitude'] as num).toDouble();

  if (startLatitude == destinationLatitude &&
      startLongitude == destinationLongitude) {
    _showMessage('Start and destination cannot be the same.');
    return;
  }

  setState(() {
    _isCalculatingRoute = true;
    _routeResult = null;
  });

  try {
    await OfflineRoutingService.instance.initialize();

    final result =
        await OfflineRouteEngine.instance.calculateRoute(
      databasePath:
          OfflineRoutingService.instance.databasePath,
      startLongitude: startLongitude,
      startLatitude: startLatitude,
      destinationLongitude: destinationLongitude,
      destinationLatitude: destinationLatitude,
      mode: _travelMode,
    );

    if (!mounted) return;

    if (result['success'] == true) {
  setState(() {
    _routeResult = result;
    _isRoutePanelExpanded = false;
  });

      final distance =
          (result['distanceMeters'] as num).toDouble();

      _showMessage(
        'Route calculated: ${(distance / 1000).toStringAsFixed(2)} km',
      );
    } else {
      _showMessage(
        result['message']?.toString() ?? 'No route found.',
      );
    }
  } catch (error) {
    if (mounted) {
      _showMessage('Route calculation failed: $error');
    }
  } finally {
    if (mounted) {
      setState(() {
        _isCalculatingRoute = false;
      });
    }
  }
}


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Check GPS service and request permission.
  Future<void> _initializeLocation() async {
    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage(
          'Please enable GPS / Location services.',
        );
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage(
          'Location permission was denied.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission is permanently denied. '
          'Enable it in App Settings.',
        );
        return;
      }

      if (!mounted) return;

      setState(() {
  _locations = geolocatorUserLocations();
  _tracking = UserLocationTracking.position;
});

// Get the actual GPS coordinates for offline routing.
try {
  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 15),
    ),
  );

  if (!mounted) return;

  setState(() {
  _currentPosition = position;

  if (widget.destinationLatitude != null &&
      widget.destinationLongitude != null) {
    _routeStart = {
      'name': 'My Current Location',
      'latitude': position.latitude,
      'longitude': position.longitude,
    };
  }
});

  debugPrint(
    'Current GPS: ${position.latitude}, ${position.longitude}',
  );
} catch (e) {
  debugPrint('Unable to get current GPS coordinates: $e');
}
    } catch (e) {
      _showMessage('Unable to access GPS: $e');
    }
  }

  // Recenter the map on the current position.
  Future<void> _recenterOnUser() async {
    if (_locations == null) {
      await _initializeLocation();
      return;
    }

    if (!mounted) return;

    setState(() {
      _tracking = UserLocationTracking.position;
    });
  }

  // Display messages.
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF172438),
      ),
    );
  }

List<Geographic> get _routePoints {
  if (_routeResult == null) return [];

  final coordinates = _routeResult!['coordinates'] as List;

  return coordinates.map((point) {
    final pair = point as List;

    return Geographic(
      lon: (pair[0] as num).toDouble(),
      lat: (pair[1] as num).toDouble(),
    );
  }).toList();
}

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Offline Navigation',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Kerala • OpenStreetMap',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white60,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'My Location',
            onPressed: _recenterOnUser,
            icon: const Icon(
              Icons.my_location_rounded,
              color: teal,
            ),
          ),
        ],
      ),

      body: Stack(
        children: [

          // MAP
          FutureBuilder<MapStyle>(
            future: _offlineStyle,

            builder: (context, snapshot) {

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: teal,
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Failed to load Kerala offline map:\n'
                      '${snapshot.error}',
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return MapLibreMap(
                 onMapCreated: (controller) {
                   _mapController = controller;

                   if (widget.destinationLatitude != null &&
                    widget.destinationLongitude != null) {
                    controller.animateCamera(
                     CameraUpdate.position(
                     center: Geographic(
                     lon: widget.destinationLongitude!,
                     lat: widget.destinationLatitude!,
                    ),
                 zoom: 15,
               ),
               );
             }
           },

                options: MapOptions(
                 style: snapshot.data!,

                  initCamera: .position(
                    center: Geographic(
                      lon: keralaLongitude,
                      lat: keralaLatitude,
                    ),
                    zoom: 7,
                  ),
                ),
                layers: [
                  if (_routePoints.length >= 2)
  PolylineLayer(
    polylines: [
      Feature(
        geometry: LineString.from(_routePoints),
      ),
    ],
    color: const .literal(Color(0xFF19B6A0)),
    width: const .literal(5),
  ),
  if (_selectedPlace != null)
    MarkerLayer(
      points: [
        Feature(
          geometry: Point(
            Geographic(
              lon: (_selectedPlace!['longitude'] as num).toDouble(),
              lat: (_selectedPlace!['latitude'] as num).toDouble(),
            ),
          ),
        ),
      ],
      icon: const .iconData(
        Icons.location_on,
        color: teal,
        size: 42,
      ),
      iconAnchor: const .literal(IconAnchor.bottom),
    ),
],
                children: [

                  // LIVE GPS LOCATION
                  if (_locations != null)
                    UserLocationLayer(
                      locations: _locations!,
                      tracking: _tracking,
                      trackingZoom: 16,

                      style: const UserLocationStyle(
                        color: teal,
                        radius: 9,
                        showAccuracy: true,
                      ),

                      // When the user manually moves
                      // the map, stop automatic tracking.
                      onTrackingChanged: (tracking) {
                        if (!mounted) return;

                        setState(() {
                          _tracking = tracking;
                        });
                      },
                    ),

                  const MapScalebar(),
                  const MapCompass(),
                  const SourceAttribution(
                    keepExpanded: true,
                  ),
                ],
              );
            },
          ),

          // SEARCH BAR
          
// SEARCH BAR

Positioned(
  top: 10,
  left: 18,
  right: 18,
  child: Container(
    height: 48,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF172438),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: teal.withValues(alpha: 0.35),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(Icons.search_rounded, color: teal, size: 21),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: _searchPlaces,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
            decoration: InputDecoration(
              hintText: _searchReady
                  ? 'Search places in Kerala...'
                  : 'Loading offline search...',
              hintStyle: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        if (_searchController.text.isNotEmpty)
          IconButton(
            onPressed: () {
              _searchController.clear();
              _searchPlaces('');
              setState(() {
                _selectedPlace = null;
              });
            },
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white60,
              size: 18,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 30,
              minHeight: 30,
            ),
          ),
      ],
    ),
  ),
),


// SEARCH RESULTS
if (_showSearchResults)
  Positioned(
    top: 66,
    left: 18,
    right: 18,
    child: Container(
      constraints: const BoxConstraints(
        maxHeight: 300,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF172438),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: teal.withValues(alpha: 0.25),
        ),
      ),
      child: _searchResults.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'No matching places found.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 5),
              itemCount: _searchResults.length,
              separatorBuilder: (context, index) =>
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
              itemBuilder: (context, index) {
                final place = _searchResults[index];

                final name =
                    (place['name'] ?? 'Unnamed place').toString();

                final category =
                    (place['category'] ?? '').toString();

                final district =
                    (place['district'] ?? '').toString();

                return ListTile(
                  dense: true,
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: teal,
                    size: 21,
                  ),
                  title: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    [
                      if (category.isNotEmpty) category,
                      if (district.isNotEmpty) district,
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                    ),
                  ),
                  onTap: () => _selectPlace(place),
                );
              },
            ),
    ),
  ),

// SELECTED PLACE INFORMATION
  
// COMBINED ROUTE PLANNER PANEL

Positioned(
  bottom: 12,
  left: 14,
  right: 14,
  child: Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF172438),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: teal.withValues(alpha: 0.3),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 18,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
       // PANEL HEADER
Row(
  children: [
    Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _isRoutePanelExpanded = !_isRoutePanelExpanded;
          });
        },
        child: Row(
          children: [
            const Icon(Icons.route_rounded, color: teal, size: 21),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Route Planner',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_routeResult != null)
              Text(
                '${((_routeResult!['distanceMeters'] as num).toDouble() / 1000).toStringAsFixed(2)} km',
                style: const TextStyle(
                  color: teal,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(width: 4),
            Icon(
              _isRoutePanelExpanded
                  ? Icons.keyboard_arrow_down
                  : Icons.keyboard_arrow_up,
              color: Colors.white70,
            ),
          ],
        ),
      ),
    ),
    const SizedBox(width: 8),
    _compactModeButton(
      icon: Icons.directions_walk,
      label: 'Walk',
      selected: _travelMode == 'walk',
      onTap: () => _changeTravelMode('walk'),
    ),
    const SizedBox(width: 5),
    _compactModeButton(
      icon: Icons.directions_car,
      label: 'Drive',
      selected: _travelMode == 'drive',
      onTap: () => _changeTravelMode('drive'),
    ),
  ],
),

        // EXPANDED CONTENT
        if (_isRoutePanelExpanded) ...[
          const SizedBox(height: 12),

          // SELECTED PLACE ACTIONS
          if (_selectedPlace != null) ...[
            Text(
              (_selectedPlace!['name'] ?? 'Selected place')
                  .toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                OutlinedButton.icon(
                  onPressed: _setRouteStartFromSelected,
                  icon: const Icon(Icons.trip_origin, size: 15),
                  label: const Text('Set start'),
                ),
                OutlinedButton.icon(
                  onPressed: _setRouteDestinationFromSelected,
                  icon: const Icon(Icons.flag, size: 15),
                  label: const Text('Set destination'),
                ),
                OutlinedButton.icon(
                  onPressed: _setCurrentLocationAsStart,
                  icon: const Icon(Icons.my_location, size: 15),
                  label: const Text('Use GPS'),
                ),
              ],
            ),
            const Divider(color: Colors.white12),
          ],

          // START AND DESTINATION
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start: ${_routeStart?['name'] ?? 'Not selected'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Destination: ${_routeDestination?['name'] ?? 'Not selected'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // TRAVEL MODE
          Row(
  children: [
    Expanded(
      child: _modeButton(
        icon: Icons.directions_walk,
        label: 'Walking',
        onTap: () => _changeTravelMode('walk'),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: _modeButton(
        icon: Icons.directions_car,
        label: 'Driving',
        onTap: () => _changeTravelMode('drive'),
      ),
    ),
  ],
),

          const SizedBox(height: 10),

          // CALCULATE ROUTE
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: _isCalculatingRoute
                  ? null
                  : _calculateRoute,
              icon: _isCalculatingRoute
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.alt_route),
              label: Text(
                _isCalculatingRoute
                    ? 'Calculating...'
                    : 'Calculate Route',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
              ),
            ),
          ),

          // ROUTE RESULT
          if (_routeResult != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: teal.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.route,
                    color: teal,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Route found • '
                      '${((_routeResult!['distanceMeters'] as num).toDouble() / 1000).toStringAsFixed(2)} km',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),

          // OFFLINE MAP INFORMATION
          TextButton.icon(
            onPressed: () {
              _showMessage('Offline map data available.');
            },
            icon: const Icon(
              Icons.download_rounded,
              size: 16,
            ),
            label: const Text(
              'Offline map information',
              style: TextStyle(fontSize: 11),
            ),
            style: TextButton.styleFrom(
              foregroundColor: teal,
            ),
          ),
        ],
      ],
    ),
  ),
),



          // BOTTOM PANEL
        ],
      ),
    );
  }
  Widget _compactModeButton({
  required IconData icon,
  required String label,
  required bool selected,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: selected
    ? teal.withValues(alpha: 0.18)
    : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? teal : Colors.white24,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: selected ? teal : Colors.white70,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: selected ? teal : Colors.white70,
              fontSize: 11,
              fontWeight:
                  selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    ),
  );
}
  Widget _modeButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,

  }) {
    return SizedBox(
      height: 30,

      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 13),

        label: Text(
          label,
          style: const TextStyle(fontSize: 9),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: teal,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
