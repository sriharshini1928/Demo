import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/request_card.dart';
import '../../widgets/summary_stat_card.dart';
import '../notifications/notifications_screen.dart';
import '../requests/request_detail_screen.dart';

/// Home dashboard with live summary cards, neighbourhood filter, urgent highlights, and quick actions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onExploreTap,
    required this.onCreateTap,
    required this.onActivityTap,
  });

  final void Function({
    ServiceCategory? category,
    RequestStatus? status,
    String query,
  }) onExploreTap;
  final VoidCallback onCreateTap;
  final VoidCallback onActivityTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedNeighbourhood = 'All';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final scope = AppScope.of(context);
    await scope.requestProvider.loadRequests();
    await scope.notificationProvider.loadForUser(
      scope.authProvider.currentUser?.id,
    );
  }

  void _openDetail(ServiceRequest request) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestDetailScreen(requestId: request.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scope = AppScope.of(context);
    final auth = scope.authProvider;
    final requestProvider = scope.requestProvider;
    final notifProvider = scope.notificationProvider;

    return ListenableBuilder(
      listenable: Listenable.merge([auth, requestProvider, notifProvider]),
      builder: (context, _) {
        final user = auth.currentUser;
        final filterArea =
            _selectedNeighbourhood == 'All' ? null : _selectedNeighbourhood;

        final openCount = requestProvider.countByStatus(
          RequestStatus.open,
          neighbourhood: filterArea,
        );
        final inProgressCount = requestProvider.countByStatus(
          RequestStatus.inProgress,
          neighbourhood: filterArea,
        );
        final resolvedCount = requestProvider.countByStatus(
          RequestStatus.resolved,
          neighbourhood: filterArea,
        );

        final visibleRequests = requestProvider.requests.where((r) {
          if (filterArea != null && r.neighbourhood != filterArea) return false;
          return true;
        }).toList();

        final urgentRequests = visibleRequests
            .where((r) => r.isUrgent && !r.status.isTerminal)
            .toList();

        final firstName = (user?.name ?? 'Neighbour').split(' ').first;
        final unread = notifProvider.unreadCount;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('Servixa'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                icon: Badge.count(
                  count: unread,
                  isLabelVisible: unread > 0,
                  child: const Icon(Icons.notifications_outlined),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, $firstName',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Here is what is happening around your neighbourhood.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (query) => widget.onExploreTap(
                              query: query.trim(),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search repairs, errands, tutoring...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: IconButton(
                                tooltip: 'Search Explore',
                                icon: const Icon(Icons.arrow_forward),
                                onPressed: () => widget.onExploreTap(
                                  query: _searchController.text.trim(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', ...kNeighbourhoods].map((area) {
                          final selected = area == _selectedNeighbourhood;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: selected,
                              label: Text(area),
                              avatar: area == 'All'
                                  ? null
                                  : const Icon(
                                      Icons.location_on_outlined,
                                      size: 16,
                                    ),
                              onSelected: (_) => setState(
                                () => _selectedNeighbourhood = area,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryStatCard(
                            label: 'Open',
                            count: openCount,
                            icon: Icons.radio_button_unchecked,
                            accent: AppColors.info,
                            onTap: () => widget.onExploreTap(
                              status: RequestStatus.open,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryStatCard(
                            label: 'In Progress',
                            count: inProgressCount,
                            icon: Icons.timelapse,
                            accent: AppColors.warning,
                            onTap: () => widget.onExploreTap(
                              status: RequestStatus.inProgress,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryStatCard(
                            label: 'Resolved',
                            count: resolvedCount,
                            icon: Icons.check_circle_outline,
                            accent: AppColors.success,
                            onTap: () => widget.onExploreTap(
                              status: RequestStatus.resolved,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: widget.onCreateTap,
                          icon: const Icon(Icons.add),
                          label: const Text('Post request'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: () => widget.onExploreTap(),
                          icon: const Icon(Icons.explore_outlined),
                          label: const Text('Browse all'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: widget.onActivityTap,
                          icon: const Icon(Icons.checklist_outlined),
                          label: const Text('My activity'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Categories',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ServiceCategory.values.map((cat) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CategoryChip(
                              category: cat,
                              onTap: () => widget.onExploreTap(category: cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (urgentRequests.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Icon(
                            Icons.priority_high,
                            size: 18,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Urgent highlights',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...urgentRequests.take(3).map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: RequestCard(
                                request: r,
                                onTap: () => _openDetail(r),
                              ),
                            ),
                          ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent requests',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => widget.onExploreTap(),
                          child: const Text('View all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (requestProvider.isLoading && visibleRequests.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (visibleRequests.isEmpty)
                      EmptyStateView(
                        title: 'No requests in this area yet',
                        message:
                            'Switch neighbourhood filter or post the first request for your neighbours.',
                        actionLabel: 'Post request',
                        onAction: widget.onCreateTap,
                      )
                    else
                      ...visibleRequests.take(5).map(
                            (r) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: RequestCard(
                                request: r,
                                onTap: () => _openDetail(r),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
