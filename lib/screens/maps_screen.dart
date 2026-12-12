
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
          
        // SEARCH BAR
Positioned(
  top: 10,
  left: 20,
  child: SizedBox(
    width: 260,
    height: 38,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF172438),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(Icons.search, color: teal, size: 17),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Search a place in Kerala',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    ),
  ),
),


          // BOTTOM PANEL
          
Positioned(
  bottom: 45,
  left: 18,
  right: 18,
  child: Container(
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: const Color(0xFF172438),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: teal.withValues(alpha: 0.22),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.map_rounded, color: teal, size: 18),
            SizedBox(width: 8),
            Text(
              'Explore Kerala',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 3),

        const Text(
          'Explore roads, towns and nearby areas.',
          style: TextStyle(
            color: Colors.white60,
            fontSize: 9,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: _modeButton(
                icon: Icons.directions_walk,
                label: 'Walking',
                onTap: () {},
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _modeButton(
                icon: Icons.directions_car,
                label: 'Driving',
                onTap: () {},
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        SizedBox(
          width: double.infinity,
          height: 31,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Offline map data coming soon.'),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 14),
            label: const Text(
              'Offline map information',
              style: TextStyle(fontSize: 10),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: teal,
              side: const BorderSide(color: teal),
              padding: EdgeInsets.zero,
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
