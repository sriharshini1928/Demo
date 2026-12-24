import 'package:material_ui/material_ui.dart';

import '../providers/app_scope.dart';

/// Placeholder MainShellScreen hosting the 5 bottom-nav tabs (completed in M3b).
class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context).authProvider;
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Servixa'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Signed in as ${user?.name ?? 'Resident'} (${user?.neighbourhood ?? ''}).\nDashboard arrives in Phase 3 (M3b).',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
