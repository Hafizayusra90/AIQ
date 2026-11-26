import 'package:adapt_iq/core/usecase/usecase.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/domain/repositories/eq_reflection_repository.dart';

class GetLatestReflectionUseCase implements UseCase<EqReflectionEntry?, NoParams> {
  final EqReflectionRepository _repository;

  GetLatestReflectionUseCase(this._repository);

  @override
  Future<Result<EqReflectionEntry?>> call(NoParams params) async {
    return await _repository.getLatestReflection();
  }
}
