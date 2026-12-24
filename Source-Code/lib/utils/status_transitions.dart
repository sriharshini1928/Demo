import '../models/enums.dart';
import '../models/service_request.dart';

/// Result of checking whether a status transition or action is permitted.
class PermissionResult {
  const PermissionResult.allowed()
      : isAllowed = true,
        reason = '';

  const PermissionResult.denied(this.reason) : isAllowed = false;

  final bool isAllowed;
  final String reason;
}

/// Centralized business rules for request lifecycle transitions & role permissions.
class StatusTransitions {
  StatusTransitions._();

  static const Map<RequestStatus, List<RequestStatus>> _allowedMap = {
    RequestStatus.open: [RequestStatus.inProgress, RequestStatus.cancelled],
    RequestStatus.inProgress: [RequestStatus.resolved, RequestStatus.cancelled],
    RequestStatus.resolved: [],
    RequestStatus.cancelled: [],
  };

  /// Returns valid next statuses from [current]. Empty for terminal states.
  static List<RequestStatus> nextAllowed(RequestStatus current) =>
      List.unmodifiable(_allowedMap[current] ?? const []);

  static bool canTransition(RequestStatus from, RequestStatus to) {
    if (from.isTerminal) return false;
    return _allowedMap[from]?.contains(to) ?? false;
  }

  static PermissionResult checkTransition({
    required ServiceRequest request,
    required String userId,
    required RequestStatus toStatus,
  }) {
    if (userId.isEmpty) {
      return const PermissionResult.denied('Sign in to update request status.');
    }
    if (!request.isCreator(userId)) {
      return const PermissionResult.denied(
        'Only the request creator can change the request status.',
      );
    }
    if (request.status.isTerminal) {
      return PermissionResult.denied(
        'This request is ${request.status.label} and locked from further changes.',
      );
    }
    if (!canTransition(request.status, toStatus)) {
      return PermissionResult.denied(
        'Cannot move from ${request.status.label} to ${toStatus.label}.',
      );
    }
    return const PermissionResult.allowed();
  }

  static PermissionResult checkEdit({
    required ServiceRequest request,
    required String userId,
  }) {
    if (userId.isEmpty) {
      return const PermissionResult.denied('Sign in to edit requests.');
    }
    if (!request.isCreator(userId)) {
      return const PermissionResult.denied(
        'Only the request creator can edit this request.',
      );
    }
    if (request.status.isTerminal) {
      return PermissionResult.denied(
        '${request.status.label} requests are locked and cannot be edited.',
      );
    }
    return const PermissionResult.allowed();
  }

  static PermissionResult checkJoin({
    required ServiceRequest request,
    required String userId,
  }) {
    if (userId.isEmpty) {
      return const PermissionResult.denied('Sign in to join as a volunteer.');
    }
    if (request.isCreator(userId)) {
      return const PermissionResult.denied(
        'You cannot join your own request as a volunteer.',
      );
    }
    if (request.status.isTerminal) {
      return PermissionResult.denied(
        '${request.status.label} requests are no longer accepting volunteers.',
      );
    }
    if (request.isParticipant(userId)) {
      return const PermissionResult.denied(
        'You have already joined this request.',
      );
    }
    return const PermissionResult.allowed();
  }

  static PermissionResult checkWithdraw({
    required ServiceRequest request,
    required String userId,
  }) {
    if (userId.isEmpty) {
      return const PermissionResult.denied('Sign in to withdraw.');
    }
    if (request.status.isTerminal) {
      return PermissionResult.denied(
        'Cannot withdraw from a ${request.status.label} request.',
      );
    }
    if (!request.isParticipant(userId)) {
      return const PermissionResult.denied(
        'You are not currently volunteering for this request.',
      );
    }
    return const PermissionResult.allowed();
  }
}
