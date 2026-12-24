import 'package:material_ui/material_ui.dart';

/// Placeholder StatusBadge widget (completed in M3b).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Chip(label: Text(label));
}
