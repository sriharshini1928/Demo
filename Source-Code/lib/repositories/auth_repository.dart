import '../models/app_user.dart';

/// Authentication & profile repository contract (local or Firebase).
abstract class AuthRepository {
  Future<AppUser?> getCurrentUser();
  Future<bool> hasSeenOnboarding();
  Future<void> setOnboardingSeen();

  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String neighbourhood,
    String phone = '',
  });

  Future<void> sendPasswordReset(String email);

  Future<AppUser> updateProfile(AppUser updatedUser);

  Future<void> signOut();

  Future<void> deleteAccount(String userId);

  Future<AppUser?> getUserById(String userId);
}
