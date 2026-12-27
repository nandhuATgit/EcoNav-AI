
import 'package:material_ui/material_ui.dart';
import 'package:maplibre/maplibre.dart';

import 'package:econav_ai/services/offline_map_service.dart'
    as offline;

class ResourceLocationPickerScreen extends StatefulWidget {
  const ResourceLocationPickerScreen({super.key});

  @override
  State<ResourceLocationPickerScreen> createState() =>
      _ResourceLocationPickerScreenState();
}

class _ResourceLocationPickerScreenState
    extends State<ResourceLocationPickerScreen> {
  static const Color teal = Color(0xFF19B6A0);
  static const Color background = Color(0xFF0B1220);

  static const double keralaLatitude = 10.45;
  static const double keralaLongitude = 76.27;

  late Future<MapStyle> _offlineStyle;

  double _pickedLatitude = keralaLatitude;
  double _pickedLongitude = keralaLongitude;

  bool _hasPickedLocation = false;

  @override
  void initState() {
    super.initState();

    _offlineStyle =
        offline.OfflineMapService.loadKeralaStyle();
  }

  void _updatePickedLocation(
    MapEventCameraMoveEnd event,
  ) {
    if (!mounted) return;

    final latitude = event.camera.center.lat;
    final longitude = event.camera.center.lon;

    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return;
    }

    setState(() {
      _pickedLatitude = latitude;
      _pickedLongitude = longitude;
      _hasPickedLocation = true;
    });
  }

  void _confirmLocation() {
    if (!_hasPickedLocation) return;

    if (!_pickedLatitude.isFinite ||
        !_pickedLongitude.isFinite ||
        _pickedLatitude < -90 ||
        _pickedLatitude > 90 ||
        _pickedLongitude < -180 ||
        _pickedLongitude > 180) {
      return;
    }

    Navigator.pop(context, {
      'latitude': _pickedLatitude,
      'longitude': _pickedLongitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text(
          'Select Resource Location',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: Stack(
        children: [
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.map_outlined,
                          color: Colors.orange,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Failed to load offline map.',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _offlineStyle =
                                  offline.OfflineMapService
                                      .loadKeralaStyle();
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return MapLibreMap(
                onCameraMoveEnd: _updatePickedLocation,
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
                children: const [
                  MapScalebar(),
                  MapCompass(),
                  SourceAttribution(
                    keepExpanded: true,
                  ),
                ],
              );
            },
          ),

          // Fixed pin positioned over the map centre.
          const Center(
            child: IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(bottom: 48),
                child: Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 48,
                ),
              ),
            ),
          ),

          // Location instructions and confirmation.
          Positioned(
            left: 14,
            right: 14,
            bottom: 18,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF172438),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: teal.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Position the map under the pin',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Move and zoom the map until the pin '
                    'points to the exact resource location.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _hasPickedLocation
                            ? Icons.check_circle
                            : Icons.info_outline,
                        color: _hasPickedLocation
                            ? Colors.green
                            : Colors.orange,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          _hasPickedLocation
                              ? 'Map location selected. Confirm to save.'
                              : 'Move the map to select a location.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _hasPickedLocation
                                ? Colors.green
                                : Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _hasPickedLocation
                          ? _confirmLocation
                          : null,
                      icon: const Icon(Icons.check),
                      label: const Text('Confirm Location'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: teal,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
