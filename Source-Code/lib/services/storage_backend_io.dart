import 'storage_backend_stub.dart';

/// Placeholder Android/IO storage backend (completed in M2a).
StorageBackend createPlatformStorageBackend() => _NoopBackend();

class _NoopBackend implements StorageBackend {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> remove(String key) async {}

  @override
  Future<void> write(String key, String value) async {}
}
