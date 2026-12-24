import 'package:material_ui/material_ui.dart';

/// Placeholder EmptyStateView widget (completed in M4a).
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}
