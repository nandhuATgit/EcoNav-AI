import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/app_palette.dart';

class TypeFilterBar extends StatelessWidget {
  final ResourceType? selected;
  final ValueChanged<ResourceType?> onChanged;

  const TypeFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip(context, 'All', null, Palette.teal, Icons.apps_rounded),
          for (final t in ResourceType.values)
            _chip(context, t.label, t, t.color, t.icon),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, ResourceType? type,
      Color color, IconData icon) {
    final p = Palette.of(context);
    final isSelected = selected == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => onChanged(type),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.16) : p.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? color : p.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 15, color: isSelected ? color : p.muted),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : p.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
