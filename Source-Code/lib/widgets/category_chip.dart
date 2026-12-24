import 'package:material_ui/material_ui.dart';

/// Placeholder CategoryChip widget (completed in M3b).
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Chip(label: Text(label));
}
