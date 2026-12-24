import '../models/models.dart';

/// Repository contract for service requests, participation, comments, reports, and notifications.
abstract class ServiceRequestRepository {
  Future<List<ServiceRequest>> getAllRequests();
  Future<ServiceRequest?> getRequestById(String requestId);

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
  });

  Future<ServiceRequest> updateRequest({
    required AppUser actor,
    required ServiceRequest updated,
  });

  Future<ServiceRequest> transitionStatus({
    required AppUser actor,
    required String requestId,
    required RequestStatus toStatus,
    String note = '',
  });

  Future<ServiceRequest> joinRequest({
    required AppUser user,
    required String requestId,
  });

  Future<ServiceRequest> withdrawFromRequest({
    required AppUser user,
    required String requestId,
  });

  Future<ServiceRequest> toggleFollow({
    required AppUser user,
    required String requestId,
  });

  Future<List<RequestComment>> getComments(String requestId);

  Future<RequestComment> addComment({
    required AppUser author,
    required String requestId,
    required String body,
  });

  Future<List<Participation>> getParticipations(String requestId);

  Future<ContentReport> submitReport({
    required AppUser reporter,
    required String requestId,
    required String reason,
    String details = '',
  });

  Future<List<AppNotification>> getNotificationsForUser(String userId);
  Future<void> markNotificationRead(String notificationId);
  Future<void> markAllNotificationsRead(String userId);
}
