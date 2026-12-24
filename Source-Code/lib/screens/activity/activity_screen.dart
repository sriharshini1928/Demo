import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/request_card.dart';
import '../requests/request_detail_screen.dart';
import '../requests/request_form_screen.dart';

/// My Activity hub with 5 tabs: Created, Joined, Following, Resolved, Cancelled.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My activity'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Created'),
              Tab(text: 'Joined'),
              Tab(text: 'Following'),
              Tab(text: 'Resolved'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: Listenable.merge([
            scope.requestProvider,
            scope.authProvider,
          ]),
          builder: (context, _) {
            final user = scope.authProvider.currentUser;
            final userId = user?.id ?? '';
            final all = scope.requestProvider.requests;

            bool involved(ServiceRequest r) =>
                r.isCreator(userId) ||
                r.isParticipant(userId) ||
                r.isFollower(userId);

            final created = all.where((r) => r.isCreator(userId)).toList();
            final joined = all.where((r) => r.isParticipant(userId)).toList();
            final following = all.where((r) => r.isFollower(userId)).toList();
            final resolved = all
                .where((r) => involved(r) && r.status == RequestStatus.resolved)
                .toList();
            final cancelled = all
                .where((r) => involved(r) && r.status == RequestStatus.cancelled)
                .toList();

            return TabBarView(
              children: [
                _ActivityList(
                  items: created,
                  emptyTitle: 'No requests created yet',
                  emptyMessage: 'Requests you post will appear here for easy management.',
                  actionBuilder: (r) => r.status.isTerminal
                      ? null
                      : Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RequestFormScreen(
                                    existingRequest: r,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.error,
                              ),
                              onPressed: () async {
                                if (user == null) return;
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Cancel request?'),
                                    content: const Text(
                                      'This permanently closes the request and notifies followers.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(false),
                                        child: const Text('Keep open'),
                                      ),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppColors.error,
                                        ),
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        child: const Text('Cancel request'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await scope.requestProvider.transitionStatus(
                                    actor: user,
                                    requestId: r.id,
                                    toStatus: RequestStatus.cancelled,
                                    note: 'Cancelled from My Activity.',
                                  );
                                }
                              },
                              icon: const Icon(Icons.cancel_outlined, size: 16),
                              label: const Text('Cancel'),
                            ),
                          ],
                        ),
                ),
                _ActivityList(
                  items: joined,
                  emptyTitle: 'Not volunteering yet',
                  emptyMessage: 'Join open neighbourhood requests from Explore.',
                  actionBuilder: (r) => r.status.isTerminal || user == null
                      ? null
                      : TextButton.icon(
                          onPressed: () => scope.requestProvider
                              .withdrawFromRequest(user: user, requestId: r.id),
                          icon: const Icon(Icons.exit_to_app, size: 16),
                          label: const Text('Withdraw'),
                        ),
                ),
                _ActivityList(
                  items: following,
                  emptyTitle: 'Not following any requests',
                  emptyMessage: 'Bookmark requests to receive status updates.',
                  actionBuilder: (r) => user == null
                      ? null
                      : TextButton.icon(
                          onPressed: () => scope.requestProvider
                              .toggleFollow(user: user, requestId: r.id),
                          icon: const Icon(Icons.bookmark_remove_outlined, size: 16),
                          label: const Text('Unfollow'),
                        ),
                ),
                _ActivityList(
                  items: resolved,
                  emptyTitle: 'No resolved requests yet',
                  emptyMessage: 'Completed neighbourhood requests will be listed here.',
                ),
                _ActivityList(
                  items: cancelled,
                  emptyTitle: 'No cancelled requests',
                  emptyMessage: 'Cancelled requests you were involved in appear here.',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.items,
    required this.emptyTitle,
    required this.emptyMessage,
    this.actionBuilder,
  });

  final List<ServiceRequest> items;
  final String emptyTitle;
  final String emptyMessage;
  final Widget? Function(ServiceRequest)? actionBuilder;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyStateView(title: emptyTitle, message: emptyMessage);
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RequestCard(
                request: item,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RequestDetailScreen(requestId: item.id),
                  ),
                ),
                trailingAction: actionBuilder?.call(item),
              ),
            );
          },
        ),
      ),
    );
  }
}
