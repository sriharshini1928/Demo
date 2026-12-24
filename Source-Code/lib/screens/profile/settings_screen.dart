import 'package:material_ui/material_ui.dart';

import '../../providers/app_scope.dart';
import '../../services/backend_config.dart';
import '../../theme/app_colors.dart';

/// App settings: theme switching, notification prefs, backend readout, sign out, delete account.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your local data stays saved on this device for your next sign-in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await AppScope.of(context).authProvider.signOut();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'This removes your local profile and signs you out immediately. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep account'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await AppScope.of(context).authProvider.deleteAccount();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          scope.themeProvider,
          scope.authProvider,
        ]),
        builder: (context, _) {
          final user = scope.authProvider.currentUser;
          final mode = scope.themeProvider.themeMode;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Appearance', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Theme mode',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('System'),
                                icon: Icon(Icons.brightness_auto_outlined),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Light'),
                                icon: Icon(Icons.light_mode_outlined),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                                icon: Icon(Icons.dark_mode_outlined),
                              ),
                            ],
                            selected: {mode},
                            onSelectionChanged: (values) =>
                                scope.themeProvider.setThemeMode(values.first),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 18),
                    Text('Notifications', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: const Text('Volunteer updates'),
                            subtitle: const Text(
                              'When neighbours join or withdraw from your requests',
                            ),
                            value: user.notifyJoins,
                            onChanged: (v) => scope.authProvider
                                .updateProfile(user.copyWith(notifyJoins: v)),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Status changes'),
                            subtitle: const Text(
                              'When followed or joined requests change status',
                            ),
                            value: user.notifyStatus,
                            onChanged: (v) => scope.authProvider
                                .updateProfile(user.copyWith(notifyStatus: v)),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: const Text('Comments'),
                            subtitle: const Text(
                              'New replies on requests you created or follow',
                            ),
                            value: user.notifyComments,
                            onChanged: (v) => scope.authProvider
                                .updateProfile(user.copyWith(notifyComments: v)),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text('Storage & Backend', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.storage_outlined),
                      title: Text(BackendConfig.activeModeLabel),
                      subtitle: const Text(BackendConfig.storageDescription),
                    ),
                  ),
                  const SizedBox(height: 22),
                  OutlinedButton.icon(
                    onPressed: () => _confirmSignOut(context),
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign out'),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    onPressed: () => _confirmDeleteAccount(context),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: const Text('Delete local account'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
