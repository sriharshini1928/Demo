import '../models/models.dart';
import '../services/local_storage_service.dart';
import '../utils/status_transitions.dart';
import 'service_request_repository.dart';

/// Atomic offline-first implementation of [ServiceRequestRepository].
class LocalServiceRequestRepository implements ServiceRequestRepository {
  LocalServiceRequestRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<ServiceRequest>> getAllRequests() async {
    final list = await _loadRequests();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<ServiceRequest?> getRequestById(String requestId) async {
    final list = await _loadRequests();
    for (final item in list) {
      if (item.id == requestId) return item;
    }
    return null;
  }

  @override
  Future<ServiceRequest> createRequest({
    required AppUser creator,
    required String title,
    required String description,
    required ServiceCategory category,
    required String neighbourhood,
    required String locationDetail,
    required RequestPriority priority,
    required bool isUrgent,
    required ContactPreference contactPreference,
    DateTime? targetDate,
    List<String> tags = const [],
    List<String> imageLabels = const [],
  }) {
    return _storage.runTransaction(() async {
      final now = DateTime.now();
      final id = 'req-${now.microsecondsSinceEpoch}';
      final requests = await _loadRequests();

      final request = ServiceRequest(
        id: id,
        title: title.trim(),
        description: description.trim(),
        category: category,
        neighbourhood: neighbourhood,
        locationDetail: locationDetail.trim(),
        priority: priority,
        isUrgent: isUrgent,
        status: RequestStatus.open,
        creatorId: creator.id,
        creatorName: creator.name,
        targetDate: targetDate,
        contactPreference: contactPreference,
        tags: tags
            .map((t) => t.trim().toLowerCase())
            .where((t) => t.isNotEmpty)
            .toSet()
            .toList(),
        imageLabels: imageLabels
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList(),
        statusHistory: [
          StatusHistoryEntry(
            id: 'hist-${now.microsecondsSinceEpoch}',
            toStatus: RequestStatus.open,
            changedById: creator.id,
            changedByName: creator.name,
            note: 'Request created and opened for volunteers.',
            timestamp: now,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );

      requests.insert(0, request);
      await _saveRequests(requests);
      return request;
    });
  }

  @override
  Future<ServiceRequest> updateRequest({
    required AppUser actor,
    required ServiceRequest updated,
  }) {
    return _storage.runTransaction(() async {
      final requests = await _loadRequests();
      final index = requests.indexWhere((r) => r.id == updated.id);
      if (index == -1) throw StateError('Request not found.');

      final existing = requests[index];
      final check = StatusTransitions.checkEdit(
        request: existing,
        userId: actor.id,
      );
      if (!check.isAllowed) throw StateError(check.reason);

      final now = DateTime.now();
      final next = existing.copyWith(
        title: updated.title.trim(),
        description: updated.description.trim(),
        category: updated.category,
        neighbourhood: updated.neighbourhood,
        locationDetail: updated.locationDetail.trim(),
        priority: updated.priority,
        isUrgent: updated.isUrgent,
        targetDate: updated.targetDate,
        clearTargetDate: updated.targetDate == null,
        contactPreference: updated.contactPreference,
        tags: updated.tags
            .map((t) => t.trim().toLowerCase())
            .where((t) => t.isNotEmpty)
            .toSet()
            .toList(),
        imageLabels: updated.imageLabels,
        updatedAt: now,
      );

      requests[index] = next;
      await _saveRequests(requests);

      final recipients = {...existing.participantIds, ...existing.followerIds}
        ..remove(actor.id);
      await _appendNotifications(
        userIds: recipients,
        requestId: existing.id,
        title: 'Request updated',
        body: '${actor.name} updated "${next.title}".',
        type: NotificationType.requestEdited,
      );

      return next;
    });
  }

  @override
  Future<ServiceRequest> transitionStatus({
    required AppUser actor,
    required String requestId,
    required RequestStatus toStatus,
    String note = '',
  }) {
    return _storage.runTransaction(() async {
      final requests = await _loadRequests();
      final index = requests.indexWhere((r) => r.id == requestId);
      if (index == -1) throw StateError('Request not found.');

      final existing = requests[index];
      final check = StatusTransitions.checkTransition(
        request: existing,
        userId: actor.id,
        toStatus: toStatus,
      );
      if (!check.isAllowed) throw StateError(check.reason);

      final now = DateTime.now();
      final historyEntry = StatusHistoryEntry(
        id: 'hist-${now.microsecondsSinceEpoch}',
        fromStatus: existing.status,
        toStatus: toStatus,
        changedById: actor.id,
        changedByName: actor.name,
        note: note.trim().isEmpty
            ? 'Status moved from ${existing.status.label} to ${toStatus.label}.'
            : note.trim(),
        timestamp: now,
      );

      final next = existing.copyWith(
        status: toStatus,
        statusHistory: [...existing.statusHistory, historyEntry],
        updatedAt: now,
      );

      requests[index] = next;
      await _saveRequests(requests);

      final recipients = {...existing.participantIds, ...existing.followerIds}
        ..remove(actor.id);
      await _appendNotifications(
        userIds: recipients,
        requestId: requestId,
        title: 'Status moved to ${toStatus.label}',
        body: '"${existing.title}" is now ${toStatus.label}.',
        type: NotificationType.statusChanged,
      );

      return next;
    });
  }

  @override
  Future<ServiceRequest> joinRequest({
    required AppUser user,
    required String requestId,
  }) {
    return _storage.runTransaction(() async {
      final requests = await _loadRequests();
      final index = requests.indexWhere((r) => r.id == requestId);
      if (index == -1) throw StateError('Request not found.');

      final existing = requests[index];
      final check = StatusTransitions.checkJoin(
        request: existing,
        userId: user.id,
      );
      if (!check.isAllowed) throw StateError(check.reason);

      final now = DateTime.now();
      final nextNames = Map<String, String>.from(existing.participantNames)
        ..[user.id] = user.name;

      final next = existing.copyWith(
        participantIds: [...existing.participantIds, user.id],
        participantNames: nextNames,
        updatedAt: now,
      );
      requests[index] = next;
      await _saveRequests(requests);

      final participations = await _loadParticipations();
      final existingPartIndex = participations.indexWhere(
        (p) => p.requestId == requestId && p.userId == user.id,
      );
      if (existingPartIndex >= 0) {
        participations[existingPartIndex] =
            participations[existingPartIndex].copyWith(
          status: ParticipationStatus.active,
        );
      } else {
        participations.add(
          Participation(
            id: 'part-${now.microsecondsSinceEpoch}',
            requestId: requestId,
            userId: user.id,
            userName: user.name,
            joinedAt: now,
          ),
        );
      }
      await _saveParticipations(participations);

      await _appendNotifications(
        userIds: {existing.creatorId}..remove(user.id),
        requestId: requestId,
        title: 'New volunteer joined',
        body: '${user.name} volunteered for "${existing.title}".',
        type: NotificationType.volunteerJoined,
      );

      return next;
    });
  }

  @override
  Future<ServiceRequest> withdrawFromRequest({
    required AppUser user,
    required String requestId,
  }) {
    return _storage.runTransaction(() async {
      final requests = await _loadRequests();
      final index = requests.indexWhere((r) => r.id == requestId);
      if (index == -1) throw StateError('Request not found.');

      final existing = requests[index];
      final check = StatusTransitions.checkWithdraw(
        request: existing,
        userId: user.id,
      );
      if (!check.isAllowed) throw StateError(check.reason);

      final now = DateTime.now();
      final nextIds = List<String>.from(existing.participantIds)
        ..remove(user.id);
      final nextNames = Map<String, String>.from(existing.participantNames)
        ..remove(user.id);

      final next = existing.copyWith(
        participantIds: nextIds,
        participantNames: nextNames,
        updatedAt: now,
      );
      requests[index] = next;
      await _saveRequests(requests);

      final participations = await _loadParticipations();
      final pIndex = participations.indexWhere(
        (p) => p.requestId == requestId && p.userId == user.id,
      );
      if (pIndex >= 0) {
        participations[pIndex] = participations[pIndex].copyWith(
          status: ParticipationStatus.withdrawn,
        );
        await _saveParticipations(participations);
      }

      await _appendNotifications(
        userIds: {existing.creatorId}..remove(user.id),
        requestId: requestId,
        title: 'Volunteer withdrew',
        body: '${user.name} withdrew from "${existing.title}".',
        type: NotificationType.volunteerWithdrew,
      );

      return next;
    });
  }

  @override
  Future<ServiceRequest> toggleFollow({
    required AppUser user,
    required String requestId,
  }) {
    return _storage.runTransaction(() async {
      final requests = await _loadRequests();
      final index = requests.indexWhere((r) => r.id == requestId);
      if (index == -1) throw StateError('Request not found.');

      final existing = requests[index];
      final nextFollowers = List<String>.from(existing.followerIds);
      if (nextFollowers.contains(user.id)) {
        nextFollowers.remove(user.id);
      } else {
        nextFollowers.add(user.id);
      }

      final next = existing.copyWith(followerIds: nextFollowers);
      requests[index] = next;
      await _saveRequests(requests);
      return next;
    });
  }

  @override
  Future<List<RequestComment>> getComments(String requestId) async {
    final all = await _loadComments();
    final filtered = all.where((c) => c.requestId == requestId).toList();
    filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return filtered;
  }

  @override
  Future<RequestComment> addComment({
    required AppUser author,
    required String requestId,
    required String body,
  }) {
    return _storage.runTransaction(() async {
      final requests = await _loadRequests();
      final index = requests.indexWhere((r) => r.id == requestId);
      if (index == -1) throw StateError('Request not found.');

      final now = DateTime.now();
      final comment = RequestComment(
        id: 'cmt-${now.microsecondsSinceEpoch}',
        requestId: requestId,
        authorId: author.id,
        authorName: author.name,
        body: body.trim(),
        createdAt: now,
      );

      final comments = await _loadComments();
      comments.add(comment);
      await _saveComments(comments);

      final existing = requests[index];
      requests[index] = existing.copyWith(
        commentCount: existing.commentCount + 1,
        updatedAt: now,
      );
      await _saveRequests(requests);

      final recipients = {
        existing.creatorId,
        ...existing.participantIds,
        ...existing.followerIds,
      }..remove(author.id);

      await _appendNotifications(
        userIds: recipients,
        requestId: requestId,
        title: 'New comment on "${existing.title}"',
        body: '${author.name}: ${comment.body}',
        type: NotificationType.commentAdded,
      );

      return comment;
    });
  }

  @override
  Future<List<Participation>> getParticipations(String requestId) async {
    final all = await _loadParticipations();
    return all
        .where(
          (p) =>
              p.requestId == requestId &&
              p.status == ParticipationStatus.active,
        )
        .toList();
  }

  @override
  Future<ContentReport> submitReport({
    required AppUser reporter,
    required String requestId,
    required String reason,
    String details = '',
  }) {
    return _storage.runTransaction(() async {
      final now = DateTime.now();
      final report = ContentReport(
        id: 'rpt-${now.microsecondsSinceEpoch}',
        requestId: requestId,
        reporterId: reporter.id,
        reason: reason.trim(),
        details: details.trim(),
        createdAt: now,
      );
      final raw = await _storage.readList(LocalStorageService.reportsKey);
      raw.add(report.toJson());
      await _storage.writeList(LocalStorageService.reportsKey, raw);
      return report;
    });
  }

  @override
  Future<List<AppNotification>> getNotificationsForUser(String userId) async {
    final all = await _loadNotifications();
    final filtered = all.where((n) => n.userId == userId).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  @override
  Future<void> markNotificationRead(String notificationId) {
    return _storage.runTransaction(() async {
      final all = await _loadNotifications();
      final index = all.indexWhere((n) => n.id == notificationId);
      if (index == -1) return;
      all[index] = all[index].copyWith(isRead: true);
      await _saveNotifications(all);
    });
  }

  @override
  Future<void> markAllNotificationsRead(String userId) {
    return _storage.runTransaction(() async {
      final all = await _loadNotifications();
      final updated = all
          .map((n) => n.userId == userId ? n.copyWith(isRead: true) : n)
          .toList();
      await _saveNotifications(updated);
    });
  }

  Future<void> _appendNotifications({
    required Set<String> userIds,
    required String requestId,
    required String title,
    required String body,
    required NotificationType type,
  }) async {
    if (userIds.isEmpty) return;
    final now = DateTime.now();
    final all = await _loadNotifications();
    var counter = 0;
    for (final userId in userIds) {
      counter++;
      all.add(
        AppNotification(
          id: 'notif-${now.microsecondsSinceEpoch}-$counter',
          userId: userId,
          requestId: requestId,
          title: title,
          body: body,
          type: type,
          createdAt: now,
        ),
      );
    }
    await _saveNotifications(all);
  }

  Future<List<ServiceRequest>> _loadRequests() async =>
      (await _storage.readList(LocalStorageService.requestsKey))
          .map(ServiceRequest.fromJson)
          .toList();

  Future<void> _saveRequests(List<ServiceRequest> items) => _storage.writeList(
        LocalStorageService.requestsKey,
        items.map((e) => e.toJson()).toList(),
      );

  Future<List<Participation>> _loadParticipations() async =>
      (await _storage.readList(LocalStorageService.participationsKey))
          .map(Participation.fromJson)
          .toList();

  Future<void> _saveParticipations(List<Participation> items) =>
      _storage.writeList(
        LocalStorageService.participationsKey,
        items.map((e) => e.toJson()).toList(),
      );

  Future<List<RequestComment>> _loadComments() async =>
      (await _storage.readList(LocalStorageService.commentsKey))
          .map(RequestComment.fromJson)
          .toList();

  Future<void> _saveComments(List<RequestComment> items) => _storage.writeList(
        LocalStorageService.commentsKey,
        items.map((e) => e.toJson()).toList(),
      );

  Future<List<AppNotification>> _loadNotifications() async =>
      (await _storage.readList(LocalStorageService.notificationsKey))
          .map(AppNotification.fromJson)
          .toList();

  Future<void> _saveNotifications(List<AppNotification> items) =>
      _storage.writeList(
        LocalStorageService.notificationsKey,
        items.map((e) => e.toJson()).toList(),
      );
}
