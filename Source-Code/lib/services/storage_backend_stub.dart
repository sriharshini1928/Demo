/// Platform-agnostic key/value storage contract for Servixa.
abstract class StorageBackend {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Fallback factory used when neither Web nor IO conditional import applies.
StorageBackend createPlatformStorageBackend() => InMemoryStorageBackend();

/// Simple in-memory backing store used in unit/widget tests and fallback mode.
class InMemoryStorageBackend implements StorageBackend {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}
