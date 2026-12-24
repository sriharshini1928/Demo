import '../models/app_user.dart';
import '../services/local_storage_service.dart';
import '../services/password_hasher.dart';
import 'auth_repository.dart';

/// Offline-first AuthRepository backed by [LocalStorageService] and salted SHA-256.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<AppUser?> getCurrentUser() async {
    final userId = await _storage.readString(LocalStorageService.sessionKey);
    if (userId == null || userId.isEmpty) return null;
    return getUserById(userId);
  }

  @override
  Future<bool> hasSeenOnboarding() =>
      _storage.readBool(LocalStorageService.onboardingSeenKey);

  @override
  Future<void> setOnboardingSeen() =>
      _storage.writeBool(LocalStorageService.onboardingSeenKey, true);

  @override
  Future<AppUser?> getUserById(String userId) async {
    final users = await _loadUsers();
    for (final user in users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) {
    return _storage.runTransaction(() async {
      final normalized = email.trim().toLowerCase();
      final users = await _loadUsers();
      AppUser? match;
      for (final user in users) {
        if (user.email.toLowerCase() == normalized) {
          match = user;
          break;
        }
      }
      if (match == null) {
        throw StateError('No account found for $normalized.');
      }
      final valid = PasswordHasher.verify(
        password,
        match.passwordSalt,
        match.passwordHash,
      );
      if (!valid) {
        throw StateError('Incorrect password. Please try again.');
      }
      await _storage.writeString(LocalStorageService.sessionKey, match.id);
      await _storage.writeBool(LocalStorageService.onboardingSeenKey, true);
      return match;
    });
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String neighbourhood,
    String phone = '',
  }) {
    return _storage.runTransaction(() async {
      final normalized = email.trim().toLowerCase();
      final users = await _loadUsers();
      if (users.any((u) => u.email.toLowerCase() == normalized)) {
        throw StateError('An account with $normalized already exists.');
      }

      final salt = PasswordHasher.generateSalt();
      final newUser = AppUser(
        id: 'user-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        email: normalized,
        passwordHash: PasswordHasher.hashPassword(password, salt),
        passwordSalt: salt,
        neighbourhood: neighbourhood,
        phone: phone.trim(),
        createdAt: DateTime.now(),
      );

      users.add(newUser);
      await _saveUsers(users);
      await _storage.writeString(LocalStorageService.sessionKey, newUser.id);
      await _storage.writeBool(LocalStorageService.onboardingSeenKey, true);
      return newUser;
    });
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    final users = await _loadUsers();
    final exists = users.any((u) => u.email.toLowerCase() == normalized);
    if (!exists) {
      throw StateError('No local account matches $normalized.');
    }
    // Local offline mode cannot email externally; confirmation is shown in UI.
  }

  @override
  Future<AppUser> updateProfile(AppUser updatedUser) {
    return _storage.runTransaction(() async {
      final users = await _loadUsers();
      final index = users.indexWhere((u) => u.id == updatedUser.id);
      if (index == -1) {
        throw StateError('Account not found.');
      }
      users[index] = updatedUser;
      await _saveUsers(users);
      return updatedUser;
    });
  }

  @override
  Future<void> signOut() async {
    await _storage.remove(LocalStorageService.sessionKey);
  }

  @override
  Future<void> deleteAccount(String userId) {
    return _storage.runTransaction(() async {
      final users = await _loadUsers();
      users.removeWhere((u) => u.id == userId);
      await _saveUsers(users);
      final session = await _storage.readString(LocalStorageService.sessionKey);
      if (session == userId) {
        await _storage.remove(LocalStorageService.sessionKey);
      }
    });
  }

  Future<List<AppUser>> _loadUsers() async {
    final raw = await _storage.readList(LocalStorageService.usersKey);
    return raw.map(AppUser.fromJson).toList();
  }

  Future<void> _saveUsers(List<AppUser> users) {
    return _storage.writeList(
      LocalStorageService.usersKey,
      users.map((u) => u.toJson()).toList(),
    );
  }
}
