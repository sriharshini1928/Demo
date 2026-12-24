import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../repositories/service_request_repository.dart';

/// Tracks in-app notifications and unread badge counts for the signed-in user.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({this._repository});

  ServiceRequestRepository? _repository;
  List<AppNotification> _items = [];
  bool _isLoading = false;

  List<AppNotification> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  int get unreadCount => _items.where((n) => !n.isRead).length;

  void attachRepository(ServiceRequestRepository repository) {
    _repository = repository;
  }

  Future<void> loadForUser(String? userId) async {
    final repo = _repository;
    if (repo == null || userId == null || userId.isEmpty) {
      _items = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      _items = await repo.getNotificationsForUser(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markRead(String notificationId) async {
    final repo = _repository;
    if (repo == null) return;
    await repo.markNotificationRead(notificationId);
    _items = _items
        .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  Future<void> markAllRead(String userId) async {
    final repo = _repository;
    if (repo == null) return;
    await repo.markAllNotificationsRead(userId);
    _items = _items.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }
}
