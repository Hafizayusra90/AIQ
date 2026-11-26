import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';

abstract class AuthRepository {
  Future<Result<UserProfile>> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<UserProfile>> login({
    required String email,
    required String password,
  });

  Future<Result<UserProfile>> loginWithBiometrics();

  Future<Result<UserProfile?>> getCurrentUser();

  Future<Result<void>> logout();
}
