import 'package:material_ui/material_ui.dart';

import 'providers/app_scope.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/request_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/local_auth_repository.dart';
import 'repositories/local_service_request_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/main_shell_screen.dart';
import 'services/local_storage_service.dart';
import 'services/seed_data_service.dart';
import 'theme/app_theme.dart';

/// Root Servixa application wiring offline-first storage, auth, requests, and theming.
class ServixaApp extends StatefulWidget {
  const ServixaApp({
    super.key,
    this.storageService,
  });

  final LocalStorageService? storageService;

  @override
  State<ServixaApp> createState() => _ServixaAppState();
}

class _ServixaAppState extends State<ServixaApp> {
  late final LocalStorageService _storage;
  late final ThemeProvider _themeProvider;
  late final AuthProvider _authProvider;
  late final RequestProvider _requestProvider;
  late final NotificationProvider _notificationProvider;
  bool _bootstrapped = false;

  @override
  void initState() {
    super.initState();
    _storage = widget.storageService ?? LocalStorageService();
    final requestRepo = LocalServiceRequestRepository(_storage);
    _themeProvider = ThemeProvider(_storage);
    _authProvider = AuthProvider(LocalAuthRepository(_storage));
    _requestProvider = RequestProvider(repository: requestRepo);
    _notificationProvider = NotificationProvider(repository: requestRepo);
    _authProvider.addListener(_onAuthChanged);
    _bootstrap();
  }

  void _onAuthChanged() {
    if (_authProvider.isAuthenticated) {
      _notificationProvider.loadForUser(_authProvider.currentUser?.id);
    } else {
      _notificationProvider.loadForUser(null);
    }
  }

  Future<void> _bootstrap() async {
    await SeedDataService(_storage).ensureSeeded();
    await _themeProvider.load();
    await _requestProvider.loadRequests();
    await _authProvider.restoreSession();
    if (_authProvider.isAuthenticated) {
      await _notificationProvider.loadForUser(_authProvider.currentUser?.id);
    }
    if (!mounted) return;
    setState(() => _bootstrapped = true);
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    _themeProvider.dispose();
    _authProvider.dispose();
    _requestProvider.dispose();
    _notificationProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      themeProvider: _themeProvider,
      authProvider: _authProvider,
      requestProvider: _requestProvider,
      notificationProvider: _notificationProvider,
      child: ListenableBuilder(
        listenable: Listenable.merge([_themeProvider, _authProvider]),
        builder: (context, _) {
          Widget home;
          if (!_bootstrapped || !_authProvider.initialized) {
            home = const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Loading Servixa...'),
                  ],
                ),
              ),
            );
          } else if (_authProvider.isAuthenticated) {
            home = const MainShellScreen();
          } else if (!_authProvider.hasSeenOnboarding) {
            home = const OnboardingScreen();
          } else {
            home = const LoginScreen();
          }

          return MaterialApp(
            title: 'Servixa',
            debugShowCheckedModeBanner: false,
            themeMode: _themeProvider.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: home,
          );
        },
      ),
    );
  }
}
