import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/app_scope.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/request_card.dart';
import '../requests/request_detail_screen.dart';

/// Explore screen with keyword search, multi-criteria filter sheet, sorting, and pagination.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    this.initialCategory,
    this.initialStatus,
    this.initialQuery = '',
  });

  final ServiceCategory? initialCategory;
  final RequestStatus? initialStatus;
  final String initialQuery;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const int _pageSize = 4;

  late final TextEditingController _searchController;
  ServiceCategory? _category;
  RequestStatus? _status;
  RequestPriority? _priority;
  String? _neighbourhood;
  bool _urgentOnly = false;
  RequestSortOption _sort = RequestSortOption.newest;
  int _visibleCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _category = widget.initialCategory;
    _status = widget.initialStatus;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount {
    var count = 0;
    if (_category != null) count++;
    if (_status != null) count++;
    if (_priority != null) count++;
    if (_neighbourhood != null) count++;
    if (_urgentOnly) count++;
    return count;
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _category = null;
      _status = null;
      _priority = null;
      _neighbourhood = null;
      _urgentOnly = false;
      _visibleCount = _pageSize;
    });
  }

  List<ServiceRequest> _filterAndSort(List<ServiceRequest> all) {
    final query = _searchController.text.trim().toLowerCase();

    final filtered = all.where((r) {
      if (_category != null && r.category != _category) return false;
      if (_status != null && r.status != _status) return false;
      if (_priority != null && r.priority != _priority) return false;
      if (_neighbourhood != null && r.neighbourhood != _neighbourhood) {
        return false;
      }
      if (_urgentOnly && !r.isUrgent) return false;
      if (query.isNotEmpty) {
        final haystack = [
          r.title,
          r.description,
          r.category.label,
          r.neighbourhood,
          r.locationDetail,
          ...r.tags,
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case RequestSortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case RequestSortOption.recentlyUpdated:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case RequestSortOption.priority:
        filtered.sort((a, b) {
          final byUrgent = (b.isUrgent ? 1 : 0) - (a.isUrgent ? 1 : 0);
          if (byUrgent != 0) return byUrgent;
          final byWeight = b.priority.weight - a.priority.weight;
          if (byWeight != 0) return byWeight;
          return b.createdAt.compareTo(a.createdAt);
        });
    }

    return filtered;
  }

  Future<void> _openFilterSheet() async {
    ServiceCategory? draftCategory = _category;
    RequestStatus? draftStatus = _status;
    RequestPriority? draftPriority = _priority;
    String? draftNeighbourhood = _neighbourhood;
    bool draftUrgent = _urgentOnly;

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Filter requests',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          TextButton(
                            onPressed: () => setSheetState(() {
                              draftCategory = null;
                              draftStatus = null;
                              draftPriority = null;
                              draftNeighbourhood = null;
                              draftUrgent = false;
                            }),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<ServiceCategory?>(
                        initialValue: draftCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All categories'),
                          ),
                          ...ServiceCategory.values.map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          ),
                        ],
                        onChanged: (v) =>
                            setSheetState(() => draftCategory = v),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: draftNeighbourhood,
                        decoration: const InputDecoration(
                          labelText: 'Neighbourhood',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All neighbourhoods'),
                          ),
                          ...kNeighbourhoods.map(
                            (n) => DropdownMenuItem(value: n, child: Text(n)),
                          ),
                        ],
                        onChanged: (v) =>
                            setSheetState(() => draftNeighbourhood = v),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<RequestStatus?>(
                        initialValue: draftStatus,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All statuses'),
                          ),
                          ...RequestStatus.values.map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          ),
                        ],
                        onChanged: (v) => setSheetState(() => draftStatus = v),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<RequestPriority?>(
                        initialValue: draftPriority,
                        decoration:
                            const InputDecoration(labelText: 'Priority'),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All priorities'),
                          ),
                          ...RequestPriority.values.map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.label),
                            ),
                          ),
                        ],
                        onChanged: (v) =>
                            setSheetState(() => draftPriority = v),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Urgent requests only'),
                        value: draftUrgent,
                        onChanged: (v) => setSheetState(() => draftUrgent = v),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Apply filters'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (applied == true && mounted) {
      setState(() {
        _category = draftCategory;
        _status = draftStatus;
        _priority = draftPriority;
        _neighbourhood = draftNeighbourhood;
        _urgentOnly = draftUrgent;
        _visibleCount = _pageSize;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = AppScope.of(context).requestProvider;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          PopupMenuButton<RequestSortOption>(
            tooltip: 'Sort requests',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (option) => setState(() => _sort = option),
            itemBuilder: (_) => RequestSortOption.values
                .map(
                  (o) => PopupMenuItem(
                    value: o,
                    child: Text(o.label),
                  ),
                )
                .toList(),
          ),
          IconButton(
            tooltip: 'Filters',
            onPressed: _openFilterSheet,
            icon: Badge.count(
              count: _activeFilterCount,
              isLabelVisible: _activeFilterCount > 0,
              child: const Icon(Icons.tune),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListenableBuilder(
        listenable: provider,
        builder: (context, _) {
          final results = _filterAndSort(provider.requests);
          final paged = results.take(_visibleCount).toList();
          final hasMore = paged.length < results.length;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (_) =>
                              setState(() => _visibleCount = _pageSize),
                          decoration: InputDecoration(
                            hintText: 'Search title, tags, location...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.clear),
                                    onPressed: () => setState(() {
                                      _searchController.clear();
                                      _visibleCount = _pageSize;
                                    }),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${results.length} request${results.length == 1 ? '' : 's'} • ${_sort.label}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (_activeFilterCount > 0 ||
                                _searchController.text.isNotEmpty)
                              TextButton(
                                onPressed: _clearAllFilters,
                                child: const Text('Clear all'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: results.isEmpty
                        ? EmptyStateView(
                            icon: Icons.search_off_outlined,
                            title: 'No matching requests',
                            message:
                                'Try broadening your keywords or resetting the active filters.',
                            actionLabel: 'Reset filters',
                            onAction: _clearAllFilters,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            itemCount: paged.length + (hasMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == paged.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: OutlinedButton(
                                    onPressed: () => setState(
                                      () => _visibleCount += _pageSize,
                                    ),
                                    child: Text(
                                      'Load more (${results.length - paged.length} remaining)',
                                    ),
                                  ),
                                );
                              }
                              final request = paged[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: RequestCard(
                                  request: request,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => RequestDetailScreen(
                                        requestId: request.id,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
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
