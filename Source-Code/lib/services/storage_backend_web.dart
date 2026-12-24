import 'dart:js_interop';

import 'storage_backend_stub.dart';

@JS('window.localStorage')
external _LocalStorageJS? get _localStorage;

extension type _LocalStorageJS(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
  external void removeItem(String key);
}

/// Browser `window.localStorage` implementation for Flutter Web.
StorageBackend createPlatformStorageBackend() => _WebStorageBackend();

class _WebStorageBackend implements StorageBackend {
  final InMemoryStorageBackend _fallback = InMemoryStorageBackend();

  @override
  Future<String?> read(String key) async {
    try {
      final storage = _localStorage;
      if (storage == null) return await _fallback.read(key);
      return storage.getItem(key);
    } catch (_) {
      return _fallback.read(key);
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      final storage = _localStorage;
      if (storage == null) {
        await _fallback.write(key, value);
        return;
      }
      storage.setItem(key, value);
    } catch (_) {
      await _fallback.write(key, value);
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      final storage = _localStorage;
      if (storage == null) {
        await _fallback.remove(key);
        return;
      }
      storage.removeItem(key);
    } catch (_) {
      await _fallback.remove(key);
    }
  }
}
