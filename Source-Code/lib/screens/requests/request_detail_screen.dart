import 'package:material_ui/material_ui.dart';

/// Placeholder RequestDetailScreen (completed in M5a/M5b).
class RequestDetailScreen extends StatelessWidget {
  const RequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text('Request Detail: $requestId')));
}
