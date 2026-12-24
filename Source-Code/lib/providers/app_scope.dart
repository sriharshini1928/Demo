import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/request_provider.dart';
import '../providers/theme_provider.dart';

/// Holds app-wide providers without external state-management dependencies.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.themeProvider,
    required this.authProvider,
    required this.requestProvider,
    required this.notificationProvider,
    required super.child,
  });

  final ThemeProvider themeProvider;
  final AuthProvider authProvider;
  final RequestProvider requestProvider;
  final NotificationProvider notificationProvider;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      themeProvider != oldWidget.themeProvider ||
      authProvider != oldWidget.authProvider ||
      requestProvider != oldWidget.requestProvider ||
      notificationProvider != oldWidget.notificationProvider;
}
