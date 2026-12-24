import 'package:material_ui/material_ui.dart';

/// Placeholder MainShellScreen hosting the 5 bottom-nav tabs (completed in M3b).
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servixa')),
      body: const Center(
        child: Text('Servixa project scaffold ready.'),
      ),
    );
  }
}
