import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class ScreenHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onBack;

  const ScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.trailing,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        if (onBack != null) ...[
          IconButton(
            onPressed: onBack,
            icon: Icon(Icons.arrow_back_rounded, color: p.heading),
          ),
        ],
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: color.withOpacity(0.16),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: color, size: 23),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: p.heading,
                      fontSize: 19,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              Text(subtitle, style: TextStyle(color: p.muted, fontSize: 11)),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
