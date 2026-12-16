import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';
import '../widgets/screen_header.dart';

enum _SosState { ready, countdown, sent }

/// Demo SOS flow: confirm -> 5 second countdown (cancellable) -> "sent" screen.
/// Nothing is actually sent in this version.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  _SosState _state = _SosState.ready;
  int _seconds = 5;
  String _sentAt = '';
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _state = _SosState.countdown;
      _seconds = 5;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) {
        t.cancel();
        setState(() {
          _state = _SosState.sent;
          _sentAt = timeNow();
        });
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void _cancel() {
    _timer?.cancel();
    setState(() => _state = _SosState.ready);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 20, 20),
          child: Column(
            children: [
              ScreenHeader(
                title: 'Emergency SOS',
                subtitle: 'Demo mode - no alert is actually sent',
                icon: Icons.sos_rounded,
                color: Palette.red,
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: switch (_state) {
                    _SosState.ready => _ready(p),
                    _SosState.countdown => _countdown(p),
                    _SosState.sent => _sent(p),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ready(Palette p) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _start,
          child: Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFE64C59), Color(0xFF8E293A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                    color: Palette.red.withValues(alpha: 0.45),
                    blurRadius: 40,
                    spreadRadius: 6),
              ],
            ),
            child: const Center(
              child: Text('SOS',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3)),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text('Tap to send an alert',
            style: TextStyle(
                color: p.heading, fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          'Your location and message will be shared with your '
          'emergency contacts and nearby responders.',
          textAlign: TextAlign.center,
          style: TextStyle(color: p.muted, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }

  Widget _countdown(Palette p) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Sending SOS in',
            style: TextStyle(color: p.muted, fontSize: 14)),
        const SizedBox(height: 14),
        Text('$_seconds',
            style: const TextStyle(
                color: Palette.red, fontSize: 96, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: _cancel,
          style: OutlinedButton.styleFrom(
            foregroundColor: p.heading,
            side: BorderSide(color: p.border),
            padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('CANCEL'),
        ),
      ],
    );
  }

  Widget _sent(Palette p) {
    return ListView(
      children: [
        const SizedBox(height: 24),
        const Center(
          child: Icon(Icons.check_circle_rounded,
              color: Palette.teal, size: 72),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text('SOS alert sent (demo)',
              style: TextStyle(
                  color: p.heading,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text('Sent at $_sentAt',
              style: TextStyle(color: p.muted, fontSize: 12)),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: p.card(),
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Palette.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Shared location (demo)',
                        style: TextStyle(
                            color: p.heading,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                    const SizedBox(height: 3),
                    Text('10.5276 N, 76.2144 E',
                        style: TextStyle(color: p.muted, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: p.card(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Notified',
                  style: TextStyle(
                      color: p.heading,
                      fontWeight: FontWeight.bold,
                      fontSize: 13)),
              const SizedBox(height: 10),
              for (final EmergencyContact c in DemoData.contacts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.done_all_rounded,
                          color: Palette.teal, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('${c.name} (${c.phone})',
                            style: TextStyle(color: p.muted, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Palette.teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('Back to home'),
        ),
      ],
    );
  }
}
