import 'package:material_ui/material_ui.dart';
import '../models/models.dart';

/// All demo content lives here. In the "local data management" module,
/// replace these lists with repository / database calls.
class DemoData {
  // ---------- Resources (demo values, not real facilities) ----------
  static const List<Resource> resources = [
    Resource(
      name: 'District General Hospital',
      type: ResourceType.hospital,
      address: 'Main Road, City Centre',
      distanceKm: 2.4,
      phone: '0487 000 0001',
      open24x7: true,
      mapPosition: Offset(0.28, 0.2),
    ),
    Resource(
      name: 'Community Health Centre',
      type: ResourceType.hospital,
      address: 'Market Junction',
      distanceKm: 4.1,
      phone: '0487 000 0002',
      open24x7: false,
      mapPosition: Offset(0.8, 0.5),
    ),
    Resource(
      name: 'Govt. School Relief Camp',
      type: ResourceType.shelter,
      address: 'School Road, Ward 4',
      distanceKm: 1.2,
      phone: '0487 000 0003',
      open24x7: true,
      mapPosition: Offset(0.2, 0.5),
    ),
    Resource(
      name: 'Community Hall Shelter',
      type: ResourceType.shelter,
      address: 'Panchayat Office Compound',
      distanceKm: 3.0,
      phone: '0487 000 0004',
      open24x7: true,
      mapPosition: Offset(0.72, 0.2),
    ),
    Resource(
      name: 'Town Police Station',
      type: ResourceType.police,
      address: 'Station Road',
      distanceKm: 1.8,
      phone: '100',
      open24x7: true,
      mapPosition: Offset(0.5, 0.5),
    ),
    Resource(
      name: 'Fire & Rescue Station',
      type: ResourceType.fire,
      address: 'Bypass Road',
      distanceKm: 3.6,
      phone: '101',
      open24x7: true,
      mapPosition: Offset(0.8, 0.82),
    ),
  ];

  static const List<EmergencyContact> contacts = [
    EmergencyContact('Family contact', 'Family', '+91 00000 00001'),
    EmergencyContact('Friend contact', 'Friend', '+91 00000 00002'),
    EmergencyContact('Emergency control room', 'Helpline', '112'),
  ];

  // ---------- Messages ----------
  static final List<Conversation> conversations = [
    Conversation(
      name: 'Rescue Team - Ward 4',
      subtitle: 'Wi-Fi Direct - 120 m away',
      icon: Icons.groups_rounded,
      color: Palette0.teal,
      unread: 2,
      messages: const [
        ChatMessage(
            text: 'Boat team is on the way to School Road.',
            fromMe: false,
            time: '1:42 PM'),
        ChatMessage(
            text: 'Please stay on the first floor.',
            fromMe: false,
            time: '1:43 PM'),
      ],
    ),
    Conversation(
      name: 'Shelter Coordinator',
      subtitle: 'Bluetooth - 40 m away',
      icon: Icons.home_work_rounded,
      color: Palette0.amber,
      messages: const [
        ChatMessage(
            text: 'Do you have space for 10 more people?',
            fromMe: true,
            time: '12:58 PM'),
        ChatMessage(
            text: 'Yes, we have beds and drinking water.',
            fromMe: false,
            time: '1:02 PM'),
      ],
    ),
    Conversation(
      name: 'Nearby Volunteer',
      subtitle: 'Bluetooth - 85 m away',
      icon: Icons.person_rounded,
      color: Palette0.purple,
      messages: const [
        ChatMessage(
            text: 'I have a first-aid kit if anyone needs it.',
            fromMe: false,
            time: '11:30 AM'),
      ],
    ),
  ];

  // ---------- AI assistant (rule-based demo) ----------
  static const List<String> suggestions = [
    'What to do in a flood?',
    'Earthquake safety',
    'First aid for burns',
    'Fire safety',
    'Landslide warning signs',
    'Stop heavy bleeding',
  ];

  static const Map<String, List<String>> _keywords = {
    'flood': ['flood', 'water level', 'submerge'],
    'earthquake': ['earthquake', 'quake', 'tremor'],
    'burn': ['burn', 'scald'],
    'fire': ['fire', 'smoke'],
    'landslide': ['landslide', 'mudslide'],
    'bleeding': ['bleed', 'wound', 'cut'],
  };

  static const Map<String, String> _answers = {
    'flood':
        '1. Move to higher ground right away.\n'
            '2. Never walk or drive through moving floodwater - even 15 cm can knock you down.\n'
            '3. Switch off the main electricity supply if it is safe to reach.\n'
            '4. Carry your phone, torch, medicines, documents and drinking water.\n'
            '5. Follow instructions from local authorities and call 112 if trapped.',
    'earthquake':
        '1. DROP to your hands and knees.\n'
            '2. Take COVER under a sturdy table and protect your head.\n'
            '3. HOLD ON until the shaking stops.\n'
            '4. Stay away from windows. If outdoors, move to an open area away from buildings, trees and power lines.\n'
            '5. Expect aftershocks and check for gas leaks before re-entering.',
    'burn':
        '1. Cool the burn under cool running water for about 20 minutes.\n'
            '2. Remove rings or tight items near the burn unless stuck to the skin.\n'
            '3. Cover loosely with a clean, non-fluffy cloth or cling film.\n'
            '4. Do not apply ice, butter or toothpaste, and do not burst blisters.\n'
            '5. Get medical help for large, deep burns or burns on the face, hands or genitals.',
    'fire':
        '1. Get out and stay out - do not go back for belongings.\n'
            '2. Stay low under smoke and feel doors before opening them.\n'
            '3. Do not use lifts.\n'
            '4. If clothes catch fire: stop, drop and roll.\n'
            '5. Call 101 (fire) or 112 once you are safe.',
    'landslide':
        '- Unusual rumbling, cracks in the ground or leaning trees and poles.\n'
            '- Sudden change in stream water: muddy or suddenly lower.\n'
            '- New cracks on walls or doors that start to jam.\n'
            'During heavy rain, leave steep slopes early and move to stable ground '
            'sideways, not down the slope.',
    'bleeding':
        '1. Press firmly on the wound with a clean cloth.\n'
            '2. Do not remove a soaked cloth - add more on top.\n'
            '3. Raise the injured limb if you do not suspect a fracture.\n'
            '4. Call 108 or 112 for severe bleeding.',
  };

  static const String fallback =
      'I am a demo assistant right now and only know a few topics: floods, '
      'earthquakes, fire, burns, landslides and bleeding. Try one of the '
      'suggestions above. The offline AI model will be connected later.';

  static String aiReply(String question) {
    final q = question.toLowerCase();
    for (final e in _keywords.entries) {
      if (e.value.any(q.contains)) return _answers[e.key]!;
    }
    return fallback;
  }
}

/// Small colour constants so data file does not depend on Palette.
class Palette0 {
  static const Color teal = Color(0xFF19B6A0);
  static const Color amber = Color(0xFFF5A65B);
  static const Color purple = Color(0xFFB69CFF);
}
