import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/domain/repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;
  final bool isBiometric;

  const LoginParams({
    required this.email,
    required this.password,
    this.isBiometric = false,
  });
}

class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<Result<UserProfile>> call(LoginParams params) async {
    if (params.isBiometric) {
      return await _repository.loginWithBiometrics();
    }
    return await _repository.login(
      email: params.email,
      password: params.password,
    );
  }
}
