import 'package:material_ui/material_ui.dart';

enum ResourceType { hospital, shelter, police, fire }

extension ResourceTypeX on ResourceType {
  String get label => switch (this) {
        ResourceType.hospital => 'Hospital',
        ResourceType.shelter => 'Shelter',
        ResourceType.police => 'Police',
        ResourceType.fire => 'Fire station',
      };

  IconData get icon => switch (this) {
        ResourceType.hospital => Icons.local_hospital_rounded,
        ResourceType.shelter => Icons.home_work_rounded,
        ResourceType.police => Icons.local_police_rounded,
        ResourceType.fire => Icons.fire_truck_rounded,
      };

  Color get color => switch (this) {
        ResourceType.hospital => const Color(0xFFE64C59),
        ResourceType.shelter => const Color(0xFF19B6A0),
        ResourceType.police => const Color(0xFF4C91FF),
        ResourceType.fire => const Color(0xFFF5A65B),
      };
}

class Resource {
  final String name;
  final ResourceType type;
  final String address;
  final double distanceKm;
  final String phone;
  final bool open24x7;

  /// Position on the demo map, as a fraction (0..1) of width and height.
  final Offset mapPosition;

  const Resource({
    required this.name,
    required this.type,
    required this.address,
    required this.distanceKm,
    required this.phone,
    required this.open24x7,
    required this.mapPosition,
  });
}

class ChatMessage {
  final String text;
  final bool fromMe;
  final String time;
  const ChatMessage({
    required this.text,
    required this.fromMe,
    required this.time,
  });
}

class Conversation {
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int unread;
  final List<ChatMessage> messages;

  Conversation({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.unread = 0,
    required this.messages,
  });

  String get lastMessage => messages.isEmpty ? '' : messages.last.text;
  String get lastTime => messages.isEmpty ? '' : messages.last.time;
}

class EmergencyContact {
  final String name;
  final String relation;
  final String phone;
  const EmergencyContact(this.name, this.relation, this.phone);
}

String timeNow() {
  final n = DateTime.now();
  final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
  final m = n.minute.toString().padLeft(2, '0');
  return '$h:$m ${n.hour < 12 ? 'AM' : 'PM'}';
}
