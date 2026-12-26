
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';
import '../widgets/screen_header.dart';
import '../widgets/type_filter_bar.dart';
import 'maps_screen.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  ResourceType? _filter;
  String _query = '';

  List<Map<String, dynamic>> _resources = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResources();
  }

  Future<void> _loadResources() async {
    try {
      final data = await DatabaseHelper.instance.getAllResources();

      if (!mounted) return;

      setState(() {
        _resources = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _snack('Failed to load resources: $e');
    }
  }

  // Show only verified resources to normal users.
  List<Map<String, dynamic>> get _visible {
    return _resources.where((r) {
      final isVerified = r['verified'] == 1;

      final matchesType = _filter == null ||
          r['type'].toString().toLowerCase() ==
              _filter!.name.toLowerCase();

      final query = _query.toLowerCase();

      final matchesText = query.isEmpty ||
          r['name'].toString().toLowerCase().contains(query) ||
          r['location'].toString().toLowerCase().contains(query);

      return isVerified && matchesType && matchesText;
    }).toList();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Open the map and pass the selected resource as destination.
  void _openNavigation(Map<String, dynamic> resource) {
    final latitude = (resource['latitude'] as num?)?.toDouble();
    final longitude = (resource['longitude'] as num?)?.toDouble();

    if (latitude == null || longitude == null) {
      _snack('Coordinates are not available for this resource.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapsScreen(
          destinationName: resource['name'].toString(),
          destinationLatitude: latitude,
          destinationLongitude: longitude,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final items = _visible;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadResources,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            children: [
              const ScreenHeader(
                title: 'Resources',
                subtitle: 'Hospitals, shelters and emergency services',
                icon: Icons.local_hospital_rounded,
                color: Palette.amber,
              ),

              const SizedBox(height: 18),

              _emergencyNumbers(p),

              const SizedBox(height: 16),

              TextField(
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(color: p.heading, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search by name or area',
                  hintStyle: TextStyle(color: p.muted, fontSize: 13),
                  prefixIcon: Icon(Icons.search_rounded, color: p.muted),
                  filled: true,
                  fillColor: p.cardColor,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: p.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: p.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: Palette.teal),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TypeFilterBar(
                selected: _filter,
                onChanged: (t) => setState(() => _filter = t),
              ),

              const SizedBox(height: 16),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      _resources.isEmpty ||
                              !_resources.any((r) => r['verified'] == 1)
                          ? 'No verified resources available yet.'
                          : 'No matching resources.',
                      style: TextStyle(color: p.muted),
                    ),
                  ),
                )
              else
                for (final r in items) _resourceCard(p, r),

              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emergencyNumbers(Palette p) {
    const numbers = [
      ['112', 'Emergency'],
      ['108', 'Ambulance'],
      ['101', 'Fire'],
      ['100', 'Police'],
    ];

    return Row(
      children: [
        for (final n in numbers)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: n == numbers.last ? 0 : 8,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _snack('Calling ${n[0]} (demo)'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: Palette.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Palette.red.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        n[0],
                        style: const TextStyle(
                          color: Palette.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n[1],
                        style:
                            TextStyle(color: p.muted, fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _resourceCard(
    Palette p,
    Map<String, dynamic> r,
  ) {
    final typeName = r['type'].toString().toLowerCase();

    final type = ResourceType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => ResourceType.shelter,
    );

    final verified = r['verified'] == 1;
    final phone = r['phone']?.toString() ?? '';

    final latitude = (r['latitude'] as num?)?.toDouble();
    final longitude = (r['longitude'] as num?)?.toDouble();

    final hasCoordinates =
        latitude != null && longitude != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: p.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: type.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  type.icon,
                  color: type.color,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r['name'].toString(),
                      style: TextStyle(
                        color: p.heading,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r['location'].toString(),
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              _tag(p, type.label, type.color),
              const SizedBox(width: 8),
              _tag(
                p,
                verified ? 'Verified' : 'Unverified',
                verified ? Palette.teal : Palette.amber,
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (r['capacity'] != null)
            Text(
              'Capacity: ${r['occupancy'] ?? 0}/${r['capacity']}',
              style: TextStyle(
                color: p.muted,
                fontSize: 11,
              ),
            ),

          // Navigate button appears only when coordinates exist.
          if (hasCoordinates) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openNavigation(r),
                icon: const Icon(
                  Icons.directions_rounded,
                  size: 18,
                ),
                label: const Text('Navigate'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],

          if (phone.isNotEmpty) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _snack('Calling $phone (demo)'),
              icon: const Icon(Icons.call_rounded, size: 16),
              label: const Text('Call'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Palette.teal,
                side: const BorderSide(color: Palette.teal),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tag(Palette p, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
