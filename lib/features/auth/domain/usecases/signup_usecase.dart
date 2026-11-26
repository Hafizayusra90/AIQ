import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/domain/repositories/auth_repository.dart';

class SignUpParams {
  final String fullName;
  final String email;
  final String password;

  const SignUpParams({
    required this.fullName,
    required this.email,
    required this.password,
  });
}

class SignUpUseCase {
  final AuthRepository _repository;

  SignUpUseCase(this._repository);

  Future<Result<UserProfile>> call(SignUpParams params) async {
    return await _repository.signUp(
      fullName: params.fullName,
      email: params.email,
      password: params.password,
    );
  }
}
