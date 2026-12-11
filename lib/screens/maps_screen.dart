
import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';

class MapsScreen extends StatelessWidget {
 
  const MapsScreen({super.key});

  static const Color teal = Color(0xFF19B6A0);
  static const Color background = Color(0xFF0B1220);

  // Approximate centre of Kerala
  static const double keralaLatitude = 10.45;
  static const double keralaLongitude = 76.27;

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
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('GPS will be added in the next step.'),
                ),
              );
            },
            icon: const Icon(Icons.my_location_rounded),
          ),
        ],
      ),

      body: Stack(
        children: [
          // MAP
          MapLibreMap(
            options: MapOptions(
              // Online style for the first map test.
              style: MapStyle.url(
                'https://tiles.openfreemap.org/styles/liberty',
              ),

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
              SourceAttribution(keepExpanded: true),
            ],
          ),

          // SEARCH BAR
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF172438),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.search,
                    color: teal,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Search a place in Kerala',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // BOTTOM PANEL
          Positioned(
            bottom: 18,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFF172438),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: teal.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.map_rounded,
                        color: teal,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Explore Kerala',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  const Text(
                    'View roads, towns and surrounding areas.',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _modeButton(
                          icon: Icons.directions_walk,
                          label: 'Walking',
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _modeButton(
                          icon: Icons.directions_car,
                          label: 'Driving',
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Offline Kerala map data will be added next.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Offline map information'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: teal,
                        side: const BorderSide(color: teal),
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

  Widget _modeButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 19),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
    );
  }
}
