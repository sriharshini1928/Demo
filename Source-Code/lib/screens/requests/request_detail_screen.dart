import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/app_scope.dart';
import '../../services/share_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/date_formatter.dart';
import '../../utils/status_transitions.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/status_badge.dart';
import 'request_form_screen.dart';

/// Complete request details view with volunteer actions, contact, share, reporting, status timeline, and comments.
class RequestDetailScreen extends StatefulWidget {
  const RequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  final _commentController = TextEditingController();
  final _shareService = const ShareService();
  List<RequestComment> _comments = [];
  bool _loadingComments = true;
  bool _postingComment = false;
  bool _actionBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadComments());
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    if (!mounted) return;
    final comments = await AppScope.of(context)
        .requestProvider
        .getComments(widget.requestId);
    if (!mounted) return;
    setState(() {
      _comments = comments;
      _loadingComments = false;
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _join(ServiceRequest request) async {
    if (_actionBusy) return;
    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;

    setState(() => _actionBusy = true);
    final updated = await scope.requestProvider.joinRequest(
      user: user,
      requestId: request.id,
    );
    if (!mounted) return;
    setState(() => _actionBusy = false);

    if (updated != null) {
      await scope.notificationProvider.loadForUser(user.id);
      _toast('You joined as a volunteer!');
    } else {
      _toast(scope.requestProvider.errorMessage ?? 'Unable to join.');
    }
  }

  Future<void> _withdraw(ServiceRequest request) async {
    if (_actionBusy) return;
    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw participation?'),
        content: const Text(
          'You will be removed from the volunteer list and the creator will be notified.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep spot'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _actionBusy = true);
    final updated = await scope.requestProvider.withdrawFromRequest(
      user: user,
      requestId: request.id,
    );
    if (!mounted) return;
    setState(() => _actionBusy = false);

    if (updated != null) {
      _toast('You withdrew from this request.');
    } else {
      _toast(scope.requestProvider.errorMessage ?? 'Unable to withdraw.');
    }
  }

  Future<void> _toggleFollow(ServiceRequest request) async {
    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;
    final updated = await scope.requestProvider.toggleFollow(
      user: user,
      requestId: request.id,
    );
    if (!mounted || updated == null) return;
    _toast(
      updated.isFollower(user.id)
          ? 'Following this request for updates.'
          : 'Unfollowed request.',
    );
  }

  Future<void> _transition(
    ServiceRequest request,
    RequestStatus toStatus,
  ) async {
    final noteController = TextEditingController();
    final isCancel = toStatus == RequestStatus.cancelled;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isCancel
              ? 'Cancel this request?'
              : 'Move to ${toStatus.label}?',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isCancel
                  ? 'Cancelling locks this request permanently. Volunteers and followers will be notified.'
                  : 'Add an optional note recorded permanently in the status timeline.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Timeline note (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Back'),
          ),
          FilledButton(
            style: isCancel
                ? FilledButton.styleFrom(backgroundColor: AppColors.error)
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(isCancel ? 'Confirm cancel' : 'Update status'),
          ),
        ],
      ),
    );

    final note = noteController.text;
    noteController.dispose();

    if (confirmed != true || !mounted) return;
    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;

    final updated = await scope.requestProvider.transitionStatus(
      actor: user,
      requestId: request.id,
      toStatus: toStatus,
      note: note,
    );
    if (!mounted) return;

    if (updated != null) {
      await scope.notificationProvider.loadForUser(user.id);
      _toast('Status updated to ${toStatus.label}.');
    } else {
      _toast(scope.requestProvider.errorMessage ?? 'Status update failed.');
    }
  }

  Future<void> _showContactDialog(ServiceRequest request) async {
    final creator =
        await AppScope.of(context).authProvider.findUserById(request.creatorId);
    if (!mounted) return;

    final visible = creator?.contactVisible ?? false;
    final contactInfo = !visible
        ? 'This resident chose to keep direct phone/email private. Use the community comments thread below to coordinate safely.'
        : switch (request.contactPreference) {
            ContactPreference.phone =>
              creator!.phone.isNotEmpty
                  ? 'Phone: ${creator.phone}'
                  : 'No phone number listed. Use comments below.',
            ContactPreference.email => 'Email: ${creator!.email}',
            ContactPreference.inAppMessage =>
              'Preferred: In-app comments thread below.',
          };

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contact ${request.creatorName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preference: ${request.contactPreference.label}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Text(contactInfo),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReportDialog(ServiceRequest request) async {
    final reasons = [
      'Spam or misleading',
      'Duplicate request',
      'Inappropriate content',
      'Safety concern',
    ];
    String selectedReason = reasons.first;
    final detailsController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Report request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedReason,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: reasons
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedReason = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional details (optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Submit report'),
            ),
          ],
        ),
      ),
    );

    final details = detailsController.text;
    detailsController.dispose();

    if (submitted != true || !mounted) return;
    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;

    final ok = await scope.requestProvider.submitReport(
      reporter: user,
      requestId: request.id,
      reason: selectedReason,
      details: details,
    );
    if (!mounted) return;
    _toast(
      ok
          ? 'Report submitted. Thank you for keeping Servixa safe.'
          : 'Could not submit report.',
    );
  }

  Future<void> _share(ServiceRequest request) async {
    await _shareService.shareRequest(request);
    if (!mounted) return;
    _toast('Request summary copied to clipboard.');
  }

  Future<void> _postComment(ServiceRequest request) async {
    if (_postingComment) return;
    final error = Validators.comment(_commentController.text);
    if (error != null) {
      _toast(error);
      return;
    }

    final scope = AppScope.of(context);
    final user = scope.authProvider.currentUser;
    if (user == null) return;

    setState(() => _postingComment = true);
    final comment = await scope.requestProvider.addComment(
      author: user,
      requestId: request.id,
      body: _commentController.text,
    );
    if (!mounted) return;
    setState(() => _postingComment = false);

    if (comment != null) {
      _commentController.clear();
      setState(() => _comments = [..._comments, comment]);
    } else {
      _toast('Could not post comment.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scope = AppScope.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([scope.requestProvider, scope.authProvider]),
      builder: (context, _) {
        final request = scope.requestProvider.findById(widget.requestId);
        final user = scope.authProvider.currentUser;
        final userId = user?.id ?? '';

        if (request == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Request details')),
            body: const EmptyStateView(
              title: 'Request not found',
              message: 'This request may have been removed or unavailable.',
            ),
          );
        }

        final isCreator = request.isCreator(userId);
        final isParticipant = request.isParticipant(userId);
        final isFollower = request.isFollower(userId);
        final canEdit =
            StatusTransitions.checkEdit(request: request, userId: userId)
                .isAllowed;
        final joinCheck =
            StatusTransitions.checkJoin(request: request, userId: userId);
        final nextStatuses = StatusTransitions.nextAllowed(request.status);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Request details'),
            actions: [
              IconButton(
                tooltip: isFollower ? 'Unfollow' : 'Follow',
                icon: Icon(
                  isFollower
                      ? Icons.bookmark
                      : Icons.bookmark_border_outlined,
                ),
                onPressed: () => _toggleFollow(request),
              ),
              IconButton(
                tooltip: 'Share',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => _share(request),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            RequestFormScreen(existingRequest: request),
                      ),
                    );
                  } else if (value == 'report') {
                    _showReportDialog(request);
                  }
                },
                itemBuilder: (_) => [
                  if (canEdit)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit request'),
                    ),
                  const PopupMenuItem(
                    value: 'report',
                    child: Text('Report content'),
                  ),
                ],
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge(status: request.status),
                              Chip(
                                visualDensity: VisualDensity.compact,
                                avatar: Icon(request.category.icon, size: 16),
                                label: Text(request.category.label),
                              ),
                              Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text('${request.priority.label} priority'),
                              ),
                              if (request.isUrgent)
                                const Chip(
                                  visualDensity: VisualDensity.compact,
                                  avatar: Icon(
                                    Icons.priority_high,
                                    size: 16,
                                    color: AppColors.error,
                                  ),
                                  label: Text('Urgent'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            request.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            request.description,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _DetailRow(
                            icon: Icons.person_outline,
                            label: 'Posted by',
                            value:
                                '${request.creatorName} • ${DateFormatter.shortDateTime(request.createdAt)}',
                          ),
                          const SizedBox(height: 8),
                          _DetailRow(
                            icon: Icons.location_on_outlined,
                            label: 'Location',
                            value:
                                '${request.neighbourhood} — ${request.locationDetail}',
                          ),
                          if (request.targetDate != null) ...[
                            const SizedBox(height: 8),
                            _DetailRow(
                              icon: Icons.event_outlined,
                              label: 'Target date',
                              value:
                                  DateFormatter.shortDate(request.targetDate!),
                            ),
                          ],
                          const SizedBox(height: 8),
                          _DetailRow(
                            icon: Icons.contact_mail_outlined,
                            label: 'Contact',
                            value: request.contactPreference.label,
                          ),
                          if (request.tags.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: request.tags
                                  .map(
                                    (t) => Chip(
                                      visualDensity: VisualDensity.compact,
                                      label: Text('#$t'),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (request.imageLabels.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              'Attachments',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: request.imageLabels
                                  .map(
                                    (l) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.image_outlined,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(l),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Actions',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (!isCreator) ...[
                            if (isParticipant && !request.status.isTerminal)
                              OutlinedButton.icon(
                                onPressed: _actionBusy
                                    ? null
                                    : () => _withdraw(request),
                                icon: const Icon(Icons.exit_to_app),
                                label: const Text('Withdraw as volunteer'),
                              )
                            else if (joinCheck.isAllowed)
                              FilledButton.icon(
                                onPressed:
                                    _actionBusy ? null : () => _join(request),
                                icon: const Icon(Icons.volunteer_activism),
                                label: const Text('Join as volunteer'),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  joinCheck.reason,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => _showContactDialog(request),
                              icon: const Icon(Icons.mail_outline),
                              label: const Text('Contact requester'),
                            ),
                          ] else ...[
                            if (nextStatuses.isNotEmpty) ...[
                              Text(
                                'As the creator, you can move this request forward:',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: nextStatuses.map((status) {
                                  final isCancel =
                                      status == RequestStatus.cancelled;
                                  return isCancel
                                      ? OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            minimumSize: const Size(0, 44),
                                            foregroundColor: AppColors.error,
                                          ),
                                          onPressed: () =>
                                              _transition(request, status),
                                          icon: const Icon(
                                            Icons.cancel_outlined,
                                          ),
                                          label: const Text('Cancel request'),
                                        )
                                      : FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                            minimumSize: const Size(0, 44),
                                          ),
                                          onPressed: () =>
                                              _transition(request, status),
                                          icon: const Icon(
                                            Icons.arrow_forward,
                                          ),
                                          label: Text('Mark ${status.label}'),
                                        );
                                }).toList(),
                              ),
                            ] else
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'This request is ${request.status.label} and locked from edits or further status transitions.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              'Creators cannot volunteer for their own request.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Volunteers (${request.participantIds.length})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (request.participantIds.isEmpty)
                            Text(
                              'No volunteers yet. Be the first neighbour to help!',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: request.participantIds.map((pid) {
                                final name =
                                    request.participantNames[pid] ?? 'Volunteer';
                                return Chip(
                                  avatar: CircleAvatar(
                                    child: Text(
                                      name.substring(0, 1).toUpperCase(),
                                    ),
                                  ),
                                  label: Text(name),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status timeline',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...request.statusHistory.reversed.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: entry.toStatus ==
                                              RequestStatus.resolved
                                          ? AppColors.success
                                          : scheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              entry.fromStatus == null
                                                  ? entry.toStatus.label
                                                  : '${entry.fromStatus!.label} → ${entry.toStatus.label}',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(entry.note),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${entry.changedByName} • ${DateFormatter.shortDateTime(entry.timestamp)}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Comments (${_comments.length})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_loadingComments)
                            const Center(child: CircularProgressIndicator())
                          else if (_comments.isEmpty)
                            Text(
                              'No comments yet. Ask a question or coordinate timing below.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            )
                          else
                            ..._comments.map((c) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            c.authorName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            DateFormatter.relative(c.createdAt),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(c.body),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commentController,
                                  minLines: 1,
                                  maxLines: 3,
                                  decoration: const InputDecoration(
                                    hintText: 'Write a helpful comment...',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                tooltip: 'Post comment',
                                onPressed: _postingComment
                                    ? null
                                    : () => _postComment(request),
                                icon: const Icon(Icons.send),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
