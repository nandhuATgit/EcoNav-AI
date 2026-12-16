import 'package:material_ui/material_ui.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';
import '../widgets/screen_header.dart';
import '../widgets/type_filter_bar.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  ResourceType? _filter;
  String _query = '';

  List<Resource> get _visible {
    final list = DemoData.resources.where((r) {
      final matchesType = _filter == null || r.type == _filter;
      final matchesText = _query.isEmpty ||
          r.name.toLowerCase().contains(_query.toLowerCase()) ||
          r.address.toLowerCase().contains(_query.toLowerCase());
      return matchesType && matchesText;
    }).toList();
    list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final items = _visible;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: ListView(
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
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
                  borderSide: const BorderSide(color: Palette.teal),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TypeFilterBar(
              selected: _filter,
              onChanged: (t) => setState(() => _filter = t),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(30),
                child: Center(
                  child: Text('No matching resources.',
                      style: TextStyle(color: p.muted)),
                ),
              ),
            for (final r in items) _resourceCard(p, r),
            const SizedBox(height: 6),
            Center(
              child: Text('Demo data - real data is added in the next phase.',
                  style: TextStyle(color: p.muted, fontSize: 10)),
            ),
          ],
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
              padding: EdgeInsets.only(right: n == numbers.last ? 0 : 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _snack('Calling ${n[0]} (demo)'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: Palette.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: Palette.red.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    children: [
                      Text(n[0],
                          style: const TextStyle(
                              color: Palette.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(n[1],
                          style: TextStyle(color: p.muted, fontSize: 9)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _resourceCard(Palette p, Resource r) {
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
                  color: r.type.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(r.type.icon, color: r.type.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name,
                        style: TextStyle(
                            color: p.heading,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(r.address,
                        style: TextStyle(color: p.muted, fontSize: 11)),
                  ],
                ),
              ),
              Text('${r.distanceKm.toStringAsFixed(1)} km',
                  style: const TextStyle(
                      color: Palette.teal,
                      fontWeight: FontWeight.w600,
                      fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _tag(p, r.type.label, r.type.color),
              const SizedBox(width: 8),
              _tag(p, r.open24x7 ? 'Open 24x7' : 'Limited hours',
                  r.open24x7 ? Palette.teal : Palette.amber),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => _snack('Calling ${r.phone} (demo)'),
                icon: const Icon(Icons.call_rounded, size: 16),
                label: const Text('Call'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Palette.teal,
                  side: const BorderSide(color: Palette.teal),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(Palette p, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
