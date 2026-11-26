import 'package:adapt_iq/core/usecase/usecase.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/repositories/context_repository.dart';

class GetCurrentContextUseCase implements UseCase<ContextState, NoParams> {
  final ContextRepository _repository;

  GetCurrentContextUseCase(this._repository);

  @override
  Future<Result<ContextState>> call(NoParams params) async {
    return await _repository.evaluateCurrentContext();
  }
}
