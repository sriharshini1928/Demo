import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

/// Manages resident authentication, onboarding state, and profile updates.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _currentUser;
  bool _hasSeenOnboarding = false;
  bool _initialized = false;
  bool _isBusy = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get initialized => _initialized;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> restoreSession() async {
    _errorMessage = null;
    try {
      _hasSeenOnboarding = await _repository.hasSeenOnboarding();
      _currentUser = await _repository.getCurrentUser();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Bad state: ', '');
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    await _repository.setOnboardingSeen();
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      _currentUser = await _repository.signIn(email: email, password: password);
      _hasSeenOnboarding = true;
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String neighbourhood,
    String phone = '',
  }) async {
    return _run(() async {
      _currentUser = await _repository.register(
        name: name,
        email: email,
        password: password,
        neighbourhood: neighbourhood,
        phone: phone,
      );
      _hasSeenOnboarding = true;
    });
  }

  Future<bool> sendPasswordReset(String email) async {
    return _run(() async {
      await _repository.sendPasswordReset(email);
    });
  }

  Future<bool> updateProfile(AppUser updatedUser) async {
    return _run(() async {
      _currentUser = await _repository.updateProfile(updatedUser);
    });
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    final user = _currentUser;
    if (user == null) return false;
    return _run(() async {
      await _repository.deleteAccount(user.id);
      _currentUser = null;
    });
  }

  Future<AppUser?> findUserById(String userId) => _repository.getUserById(userId);

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
