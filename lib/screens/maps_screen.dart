import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';
import '../widgets/screen_header.dart';
import '../widgets/type_filter_bar.dart';

/// Demo navigation screen. The map is drawn locally (no internet, no API key),
/// so it also works in airplane mode. Replace with real offline maps later.
class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  static const Offset _user = Offset(0.5, 0.82);

  ResourceType? _filter;
  Resource? _selected;
  bool _routing = false;

  List<Resource> get _visible => DemoData.resources
      .where((r) => _filter == null || r.type == _filter)
      .toList();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            children: [
              ScreenHeader(
                title: 'Navigation',
                subtitle: 'Offline map (demo)',
                icon: Icons.map_rounded,
                color: Palette.teal,
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: Palette.teal.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.wifi_off_rounded,
                          size: 13, color: Palette.teal),
                      SizedBox(width: 5),
                      Text('Offline',
                          style: TextStyle(
                              color: Palette.teal,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TypeFilterBar(
                selected: _filter,
                onChanged: (t) => setState(() {
                  _filter = t;
                  _selected = null;
                  _routing = false;
                }),
              ),
              const SizedBox(height: 12),
              Expanded(child: _map(p)),
              const SizedBox(height: 12),
              _bottomPanel(p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _map(Palette p) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: p.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapPainter(
                      dark: p.isDark,
                      user: _user,
                      target: _routing ? _selected?.mapPosition : null,
                    ),
                  ),
                ),
                for (final r in _visible)
                  Positioned(
                    left: r.mapPosition.dx * w - 19,
                    top: r.mapPosition.dy * h - 19,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selected = r;
                        _routing = false;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: r.type.color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: _selected == r ? 3 : 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: r.type.color.withOpacity(0.5),
                              blurRadius: _selected == r ? 14 : 6,
                            ),
                          ],
                        ),
                        child: Icon(r.type.icon, color: Colors.white, size: 19),
                      ),
                    ),
                  ),
                Positioned(
                  left: _user.dx * w - 11,
                  top: _user.dy * h - 11,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Palette.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                            color: Palette.blue.withOpacity(0.5),
                            blurRadius: 12,
                            spreadRadius: 3),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: _user.dx * w - 20,
                  top: _user.dy * h + 14,
                  child: const Text('You',
                      style: TextStyle(
                          color: Palette.blue,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bottomPanel(Palette p) {
    final r = _selected;

    if (r == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: p.card(),
        child: Text(
          'Tap a marker to see details and start a route.',
          style: TextStyle(color: p.muted, fontSize: 12),
        ),
      );
    }

    final minutes = (r.distanceKm / 25 * 60).round().clamp(1, 999);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: p.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(r.type.icon, color: r.type.color, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(r.name,
                    style: TextStyle(
                        color: p.heading,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _routing
                ? '${r.distanceKm.toStringAsFixed(1)} km - about $minutes min by road (demo estimate)'
                : '${r.address} - ${r.distanceKm.toStringAsFixed(1)} km away',
            style: TextStyle(color: p.muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _routing = !_routing),
              icon: Icon(_routing ? Icons.close_rounded : Icons.navigation_rounded,
                  size: 18),
              label: Text(_routing ? 'Stop route' : 'Start route'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _routing ? Palette.red : Palette.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final bool dark;
  final Offset user;
  final Offset? target;

  _MapPainter({required this.dark, required this.user, this.target});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xFF0F1A2B) : const Color(0xFFE8EEF5),
    );

    // City blocks
    final block = Paint()
      ..color = dark ? const Color(0xFF16243A) : const Color(0xFFF7F9FC);
    for (final x in [0.0, 0.2, 0.5, 0.8]) {
      for (final y in [0.0, 0.2, 0.5, 0.82]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x * w + 8, y * h + 8, w * 0.2 - 16, h * 0.15),
            const Radius.circular(8),
          ),
          block,
        );
      }
    }

    // River
    final river = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.3, h * 0.6, w * 0.55, h * 0.68)
      ..quadraticBezierTo(w * 0.8, h * 0.76, w, h * 0.66);
    canvas.drawPath(
      river,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..color = const Color(0xFF2A6FB0).withOpacity(dark ? 0.45 : 0.35),
    );

    // Roads
    final road = Paint()
      ..strokeWidth = 7
      ..color = dark ? const Color(0xFF263650) : Colors.white;
    for (final y in [0.2, 0.5, 0.82]) {
      canvas.drawLine(Offset(0, y * h), Offset(w, y * h), road);
    }
    for (final x in [0.2, 0.5, 0.8]) {
      canvas.drawLine(Offset(x * w, 0), Offset(x * w, h), road);
    }

    // Route (follows the roads: up the main road, then across)
    if (target != null) {
      final a = Offset(user.dx * w, user.dy * h);
      final b = Offset(target!.dx * w, target!.dy * h);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(a.dx, b.dy)
        ..lineTo(b.dx, b.dy);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = Palette.blue;
      for (final m in path.computeMetrics()) {
        double d = 0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, d + 12), paint);
          d += 20;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.dark != dark || old.target != target;
}
