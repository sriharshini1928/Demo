import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../repositories/service_request_repository.dart';

/// Holds live service requests, filters, comments, and mutations.
class RequestProvider extends ChangeNotifier {
  RequestProvider({this._repository});

  ServiceRequestRepository? _repository;

  List<ServiceRequest> _requests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ServiceRequest> get requests => List.unmodifiable(_requests);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void attachRepository(ServiceRequestRepository repository) {
    _repository = repository;
  }

  int get openCount =>
      _requests.where((r) => r.status == RequestStatus.open).length;
  int get inProgressCount =>
      _requests.where((r) => r.status == RequestStatus.inProgress).length;
  int get resolvedCount =>
      _requests.where((r) => r.status == RequestStatus.resolved).length;

  int countByStatus(RequestStatus status, {String? neighbourhood}) {
    return _requests.where((r) {
      if (neighbourhood != null &&
          neighbourhood.isNotEmpty &&
          r.neighbourhood != neighbourhood) {
        return false;
      }
      return r.status == status;
    }).length;
  }

  ServiceRequest? findById(String id) {
    for (final r in _requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> loadRequests() async {
    final repo = _repository;
    if (repo == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _requests = await repo.getAllRequests();
    } catch (e) {
      _errorMessage = _cleanError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ServiceRequest?> createRequest({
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
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final created = await repo.createRequest(
        creator: creator,
        title: title,
        description: description,
        category: category,
        neighbourhood: neighbourhood,
        locationDetail: locationDetail,
        priority: priority,
        isUrgent: isUrgent,
        contactPreference: contactPreference,
        targetDate: targetDate,
        tags: tags,
        imageLabels: imageLabels,
      );
      _requests = [created, ..._requests];
      notifyListeners();
      return created;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<ServiceRequest?> updateRequest({
    required AppUser actor,
    required ServiceRequest updated,
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final saved = await repo.updateRequest(actor: actor, updated: updated);
      _replace(saved);
      return saved;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<ServiceRequest?> transitionStatus({
    required AppUser actor,
    required String requestId,
    required RequestStatus toStatus,
    String note = '',
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final saved = await repo.transitionStatus(
        actor: actor,
        requestId: requestId,
        toStatus: toStatus,
        note: note,
      );
      _replace(saved);
      return saved;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<ServiceRequest?> joinRequest({
    required AppUser user,
    required String requestId,
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final saved = await repo.joinRequest(user: user, requestId: requestId);
      _replace(saved);
      return saved;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<ServiceRequest?> withdrawFromRequest({
    required AppUser user,
    required String requestId,
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final saved = await repo.withdrawFromRequest(
        user: user,
        requestId: requestId,
      );
      _replace(saved);
      return saved;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<ServiceRequest?> toggleFollow({
    required AppUser user,
    required String requestId,
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final saved = await repo.toggleFollow(user: user, requestId: requestId);
      _replace(saved);
      return saved;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<List<RequestComment>> getComments(String requestId) async {
    final repo = _repository;
    if (repo == null) return const [];
    return repo.getComments(requestId);
  }

  Future<RequestComment?> addComment({
    required AppUser author,
    required String requestId,
    required String body,
  }) async {
    final repo = _repository;
    if (repo == null) return null;
    try {
      _errorMessage = null;
      final comment = await repo.addComment(
        author: author,
        requestId: requestId,
        body: body,
      );
      final refreshed = await repo.getRequestById(requestId);
      if (refreshed != null) _replace(refreshed);
      return comment;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return null;
    }
  }

  Future<List<Participation>> getParticipations(String requestId) async {
    final repo = _repository;
    if (repo == null) return const [];
    return repo.getParticipations(requestId);
  }

  Future<bool> submitReport({
    required AppUser reporter,
    required String requestId,
    required String reason,
    String details = '',
  }) async {
    final repo = _repository;
    if (repo == null) return false;
    try {
      _errorMessage = null;
      await repo.submitReport(
        reporter: reporter,
        requestId: requestId,
        reason: reason,
        details: details,
      );
      return true;
    } catch (e) {
      _errorMessage = _cleanError(e);
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _replace(ServiceRequest updated) {
    final index = _requests.indexWhere((r) => r.id == updated.id);
    if (index >= 0) {
      _requests[index] = updated;
    } else {
      _requests.insert(0, updated);
    }
    notifyListeners();
  }

  String _cleanError(Object error) =>
      error.toString().replaceFirst('Bad state: ', '');
}
