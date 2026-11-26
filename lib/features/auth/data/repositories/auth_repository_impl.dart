import 'package:adapt_iq/core/error/failures.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:adapt_iq/features/auth/data/models/user_profile_model.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._localDataSource);

  @override
  Future<Result<UserProfile>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final cleanName = fullName.trim();
      final cleanEmail = email.trim().toLowerCase();
      final cleanPass = password.trim();

      if (cleanName.isEmpty) {
        return const Error(ValidationFailure('Please enter your full name.'));
      }
      if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
        return const Error(ValidationFailure('Please enter a valid email address.'));
      }
      if (cleanPass.length < 6) {
        return const Error(ValidationFailure('Password must be at least 6 characters.'));
      }

      final existingUser = await _localDataSource.getUserByEmail(cleanEmail);
      if (existingUser != null && existingUser.id != 'user_seed_01') {
        return const Error(ValidationFailure('An account with this email already exists locally.'));
      }

      final newUser = UserProfileModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        fullName: cleanName,
        email: cleanEmail,
        passwordHash: cleanPass, // In production, salt/hash locally
        isBiometricsEnabled: true,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      await _localDataSource.saveUser(newUser);
      await _localDataSource.setCurrentSessionUser(newUser);

      return Success(newUser);
    } catch (e) {
      return Error(StorageFailure('Failed to create local account: $e'));
    }
  }

  @override
  Future<Result<UserProfile>> login({
    required String email,
    required String password,
  }) async {
    try {
      final cleanEmail = email.trim().toLowerCase();
      final cleanPass = password.trim();

      if (cleanEmail.isEmpty) {
        return const Error(ValidationFailure('Please enter your email or username.'));
      }
      if (cleanPass.isEmpty) {
        return const Error(ValidationFailure('Please enter your password.'));
      }

      final user = await _localDataSource.getUserByEmail(cleanEmail);
      if (user == null || user.passwordHash != cleanPass) {
        return const Error(ValidationFailure('Invalid email/username or password.'));
      }

      final updated = user.copyWith(lastLoginAt: DateTime.now());
      final updatedModel = UserProfileModel.fromEntity(updated);

      await _localDataSource.saveUser(updatedModel);
      await _localDataSource.setCurrentSessionUser(updatedModel);

      return Success(updated);
    } catch (e) {
      return Error(StorageFailure('Login failed: $e'));
    }
  }

  @override
  Future<Result<UserProfile>> loginWithBiometrics() async {
    try {
      // First check if there is an existing session user or default architect user
      var user = await _localDataSource.getCurrentSessionUser();
      user ??= await _localDataSource.getUserByEmail('architect@adaptiq.local');

      if (user == null) {
        return const Error(ValidationFailure('No biometric profile found. Please log in with password first.'));
      }

      final updated = user.copyWith(lastLoginAt: DateTime.now());
      final updatedModel = UserProfileModel.fromEntity(updated);

      await _localDataSource.saveUser(updatedModel);
      await _localDataSource.setCurrentSessionUser(updatedModel);

      return Success(updated);
    } catch (e) {
      return Error(StorageFailure('Biometric authentication failed: $e'));
    }
  }

  @override
  Future<Result<UserProfile?>> getCurrentUser() async {
    try {
      final user = await _localDataSource.getCurrentSessionUser();
      return Success(user);
    } catch (e) {
      return Error(StorageFailure('Failed to check auth state: $e'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _localDataSource.clearCurrentSession();
      return const Success(null);
    } catch (e) {
      return Error(StorageFailure('Failed to log out: $e'));
    }
  }
}
