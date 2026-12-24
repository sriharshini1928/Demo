import 'package:material_ui/material_ui.dart';

import '../../models/enums.dart';
import '../../providers/app_scope.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/empty_state_view.dart';
import '../requests/request_detail_screen.dart';

/// Notification centre showing unread indicators, mark-read actions, and deep links.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationType type) => switch (type) {
        NotificationType.volunteerJoined => Icons.group_add_outlined,
        NotificationType.volunteerWithdrew => Icons.group_remove_outlined,
        NotificationType.statusChanged => Icons.sync_alt,
        NotificationType.commentAdded => Icons.chat_bubble_outline,
        NotificationType.requestEdited => Icons.edit_outlined,
        NotificationType.system => Icons.notifications_active_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        scope.notificationProvider,
        scope.authProvider,
      ]),
      builder: (context, _) {
        final items = scope.notificationProvider.items;
        final userId = scope.authProvider.currentUser?.id;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (items.any((n) => !n.isRead) && userId != null)
                TextButton(
                  onPressed: () =>
                      scope.notificationProvider.markAllRead(userId),
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: items.isEmpty
              ? const EmptyStateView(
                  icon: Icons.notifications_none_outlined,
                  title: 'You are all caught up',
                  message:
                      'Updates on your requests, volunteers, and comments will appear here.',
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final notif = items[index];
                        return Card(
                          color: notif.isRead
                              ? null
                              : scheme.primaryContainer.withValues(alpha: 0.35),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: notif.isRead
                                  ? scheme.surfaceContainerHighest
                                  : scheme.primary,
                              foregroundColor: notif.isRead
                                  ? scheme.onSurfaceVariant
                                  : scheme.onPrimary,
                              child: Icon(_iconFor(notif.type), size: 20),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    notif.title,
                                    style: TextStyle(
                                      fontWeight: notif.isRead
                                          ? FontWeight.w500
                                          : FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (!notif.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: scheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(notif.body),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormatter.relative(notif.createdAt),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () async {
                              if (!notif.isRead) {
                                await scope.notificationProvider
                                    .markRead(notif.id);
                              }
                              if (notif.requestId != null && context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => RequestDetailScreen(
                                      requestId: notif.requestId!,
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
        );
      },
    );
  }
}
