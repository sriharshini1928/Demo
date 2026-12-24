/// Active persistence backend configuration.
enum BackendMode {
  localOfflineFirst('Local Offline-First'),
  firebaseCloud('Firebase Cloud (Adapter Ready)');

  const BackendMode(this.label);

  final String label;
}

class BackendConfig {
  BackendConfig._();

  static const BackendMode activeMode = BackendMode.localOfflineFirst;

  static String get activeModeLabel => activeMode.label;

  static const String storageDescription =
      'Android SharedPreferences & Web localStorage with serialized transactions.';

  static const String firebaseBlueprintNote =
      'Security rules, indexes, and repository adapter live in Source-Code/backend/.';
}
