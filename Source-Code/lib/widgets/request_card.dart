import 'package:material_ui/material_ui.dart';

/// Placeholder RequestCard widget (completed in M3b).
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Card(child: ListTile(title: Text(title)));
}
