import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';

/// Selectable category chip displaying icon and label.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    this.selected = false,
    this.onTap,
  });

  final ServiceCategory category;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FilterChip(
      selected: selected,
      label: Text(category.label),
      avatar: Icon(
        category.icon,
        size: 16,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
      ),
      onSelected: onTap != null ? (_) => onTap!() : null,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }
}
