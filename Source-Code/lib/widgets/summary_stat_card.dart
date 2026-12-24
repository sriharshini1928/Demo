import 'package:material_ui/material_ui.dart';

/// Placeholder SummaryStatCard widget (completed in M3b).
class SummaryStatCard extends StatelessWidget {
  const SummaryStatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      Card(child: ListTile(title: Text(value), subtitle: Text(label)));
}
