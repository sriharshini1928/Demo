import 'dart:async';
import 'dart:convert';

import 'storage_backend_stub.dart';
import 'storage_backend_stub.dart'
    if (dart.library.js_interop) 'storage_backend_web.dart'
    if (dart.library.io) 'storage_backend_io.dart' as platform_storage;

/// Offline-first JSON storage service with a serialized transaction queue.
class LocalStorageService {
  LocalStorageService({StorageBackend? backend})
      : _backend = backend ?? platform_storage.createPlatformStorageBackend();

  final StorageBackend _backend;
  Future<void> _queue = Future.value();

  static const String usersKey = 'servixa_users_v1';
  static const String sessionKey = 'servixa_session_user_id_v1';
  static const String onboardingSeenKey = 'servixa_onboarding_seen_v1';
  static const String requestsKey = 'servixa_requests_v1';
  static const String participationsKey = 'servixa_participations_v1';
  static const String commentsKey = 'servixa_comments_v1';
  static const String notificationsKey = 'servixa_notifications_v1';
  static const String reportsKey = 'servixa_reports_v1';
  static const String themeModeKey = 'servixa_theme_mode_v1';
  static const String seededKey = 'servixa_seeded_v1';

  /// Executes [action] sequentially so concurrent read-modify-write calls stay atomic.
  Future<T> runTransaction<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        final result = await action();
        completer.complete(result);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<String?> readString(String key) => _backend.read(key);

  Future<void> writeString(String key, String value) =>
      _backend.write(key, value);

  Future<void> remove(String key) => _backend.remove(key);

  Future<bool> readBool(String key, {bool fallback = false}) async {
    final raw = await _backend.read(key);
    if (raw == null) return fallback;
    return raw == 'true';
  }

  Future<void> writeBool(String key, bool value) =>
      _backend.write(key, value ? 'true' : 'false');

  Future<List<Map<String, dynamic>>> readList(String key) async {
    final raw = await _backend.read(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> items) {
    return _backend.write(key, jsonEncode(items));
  }

  Future<Map<String, dynamic>?> readMap(String key) async {
    final raw = await _backend.read(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeMap(String key, Map<String, dynamic> value) {
    return _backend.write(key, jsonEncode(value));
  }
}
