import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  Future<Result<UserProfile?>> call() async {
    return await _repository.getCurrentUser();
  }
}
