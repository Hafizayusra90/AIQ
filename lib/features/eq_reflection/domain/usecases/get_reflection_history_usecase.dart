import 'package:adapt_iq/core/usecase/usecase.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/domain/repositories/eq_reflection_repository.dart';

class GetReflectionHistoryUseCase implements UseCase<List<EqReflectionEntry>, int> {
  final EqReflectionRepository _repository;

  GetReflectionHistoryUseCase(this._repository);

  @override
  Future<Result<List<EqReflectionEntry>>> call(int limit) async {
    return await _repository.getReflectionHistory(limit: limit);
  }
}
