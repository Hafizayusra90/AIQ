import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';

abstract class EqReflectionRepository {
  Future<Result<void>> logReflection(EqReflectionEntry entry);
  Future<Result<EqReflectionEntry?>> getLatestReflection();
  Future<Result<List<EqReflectionEntry>>> getReflectionHistory({int limit = 20});
  Stream<EqReflectionEntry?> watchLatestReflection();
}
