import 'package:flutter/services.dart';

import 'storage_backend_stub.dart';

/// Android SharedPreferences MethodChannel implementation with test fallback.
StorageBackend createPlatformStorageBackend() => _AndroidChannelStorageBackend();

class _AndroidChannelStorageBackend implements StorageBackend {
  static const MethodChannel _channel = MethodChannel('com.servixa/storage');
  final InMemoryStorageBackend _fallback = InMemoryStorageBackend();

  @override
  Future<String?> read(String key) async {
    try {
      return await _channel.invokeMethod<String>('read', {'key': key});
    } on MissingPluginException {
      return _fallback.read(key);
    } on PlatformException {
      return _fallback.read(key);
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _channel.invokeMethod<void>('write', {'key': key, 'value': value});
    } on MissingPluginException {
      await _fallback.write(key, value);
    } on PlatformException {
      await _fallback.write(key, value);
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _channel.invokeMethod<void>('remove', {'key': key});
    } on MissingPluginException {
      await _fallback.remove(key);
    } on PlatformException {
      await _fallback.remove(key);
    }
  }
}
