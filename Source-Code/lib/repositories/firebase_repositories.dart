import '../models/models.dart';
import 'auth_repository.dart';
import 'service_request_repository.dart';

/// Adapter blueprint for swapping Servixa from Local Offline-First to Firebase.
///
/// To activate Firebase in production:
/// 1. Add `firebase_core`, `firebase_auth`, `cloud_firestore`, and `firebase_storage`
///    to `pubspec.yaml`.
/// 2. Configure `firebase_options.dart` via `flutterfire configure`.
/// 3. Deploy security rules and indexes from `Source-Code/backend/`.
/// 4. Replace the repository instantiations in `lib/app.dart` with these classes.
class FirebaseAuthRepository implements AuthRepository {
  UnsupportedError _unconfigured() => UnsupportedError(
        'FirebaseAuthRepository is not active in Offline-First mode. '
        'See Source-Code/README.md for Firebase activation steps.',
      );

  @override
  Future<void> deleteAccount(String userId) async => throw _unconfigured();

  @override
  Future<AppUser?> getCurrentUser() async => throw _unconfigured();

  @override
  Future<AppUser?> getUserById(String userId) async => throw _unconfigured();

  @override
  Future<bool> hasSeenOnboarding() async => throw _unconfigured();

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String neighbourhood,
    String phone = '',
  }) async =>
      throw _unconfigured();

  @override
  Future<void> sendPasswordReset(String email) async => throw _unconfigured();

  @override
  Future<void> setOnboardingSeen() async => throw _unconfigured();

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async =>
      throw _unconfigured();

  @override
  Future<void> signOut() async => throw _unconfigured();

  @override
  Future<AppUser> updateProfile(AppUser updatedUser) async =>
      throw _unconfigured();
}

class FirebaseServiceRequestRepository implements ServiceRequestRepository {
  UnsupportedError _unconfigured() => UnsupportedError(
        'FirebaseServiceRequestRepository is not active in Offline-First mode. '
        'See Source-Code/README.md for Firebase activation steps.',
      );

  @override
  Future<RequestComment> addComment({
    required AppUser author,
    required String requestId,
    required String body,
  }) async =>
      throw _unconfigured();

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
  }) async =>
      throw _unconfigured();

  @override
  Future<List<ServiceRequest>> getAllRequests() async => throw _unconfigured();

  @override
  Future<List<RequestComment>> getComments(String requestId) async =>
      throw _unconfigured();

  @override
  Future<List<AppNotification>> getNotificationsForUser(String userId) async =>
      throw _unconfigured();

  @override
  Future<List<Participation>> getParticipations(String requestId) async =>
      throw _unconfigured();

  @override
  Future<ServiceRequest?> getRequestById(String requestId) async =>
      throw _unconfigured();

  @override
  Future<ServiceRequest> joinRequest({
    required AppUser user,
    required String requestId,
  }) async =>
      throw _unconfigured();

  @override
  Future<void> markAllNotificationsRead(String userId) async =>
      throw _unconfigured();

  @override
  Future<void> markNotificationRead(String notificationId) async =>
      throw _unconfigured();

  @override
  Future<ContentReport> submitReport({
    required AppUser reporter,
    required String requestId,
    required String reason,
    String details = '',
  }) async =>
      throw _unconfigured();

  @override
  Future<ServiceRequest> toggleFollow({
    required AppUser user,
    required String requestId,
  }) async =>
      throw _unconfigured();

  @override
  Future<ServiceRequest> transitionStatus({
    required AppUser actor,
    required String requestId,
    required RequestStatus toStatus,
    String note = '',
  }) async =>
      throw _unconfigured();

  @override
  Future<ServiceRequest> updateRequest({
    required AppUser actor,
    required ServiceRequest updated,
  }) async =>
      throw _unconfigured();

  @override
  Future<ServiceRequest> withdrawFromRequest({
    required AppUser user,
    required String requestId,
  }) async =>
      throw _unconfigured();
}
