import 'package:adapt_iq/core/usecase/usecase.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/domain/repositories/eq_reflection_repository.dart';

class SaveReflectionUseCase implements UseCase<void, EqReflectionEntry> {
  final EqReflectionRepository _repository;

  SaveReflectionUseCase(this._repository);

  @override
  Future<Result<void>> call(EqReflectionEntry params) async {
    return await _repository.logReflection(params);
  }
}
