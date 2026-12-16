import 'package:material_ui/material_ui.dart';

/// Shared colours so every new screen matches HomeScreen in light and dark mode.
class Palette {
  final bool isDark;
  const Palette._(this.isDark);

  factory Palette.of(BuildContext context) =>
      Palette._(Theme.of(context).brightness == Brightness.dark);

  static const Color teal = Color(0xFF19B6A0);
  static const Color blue = Color(0xFF4C91FF);
  static const Color red = Color(0xFFE64C59);
  static const Color amber = Color(0xFFF5A65B);
  static const Color purple = Color(0xFFB69CFF);

  Color get background =>
      isDark ? const Color(0xFF080D19) : const Color(0xFFF3F6FB);
  Color get cardColor => isDark ? const Color(0xFF121B2C) : Colors.white;
  Color get heading =>
      isDark ? const Color(0xFFF1F5F9) : const Color(0xFF17243A);
  Color get muted =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF68778D);
  Color get border =>
      isDark ? const Color(0xFF26344B) : const Color(0xFFE2E8F0);

  BoxDecoration card({double radius = 19, Color? color}) => BoxDecoration(
        color: color ?? cardColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      );
}
