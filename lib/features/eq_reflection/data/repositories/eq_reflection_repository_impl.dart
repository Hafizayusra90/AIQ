import 'dart:async';
import 'package:adapt_iq/core/error/failures.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/eq_reflection/data/datasources/eq_local_datasource.dart';
import 'package:adapt_iq/features/eq_reflection/data/models/eq_reflection_model.dart';
import 'package:adapt_iq/features/eq_reflection/domain/entities/eq_reflection_entry.dart';
import 'package:adapt_iq/features/eq_reflection/domain/repositories/eq_reflection_repository.dart';

class EqReflectionRepositoryImpl implements EqReflectionRepository {
  final EqLocalDataSource _localDataSource;
  final StreamController<EqReflectionEntry?> _reflectionStreamController =
      StreamController<EqReflectionEntry?>.broadcast();

  EqReflectionRepositoryImpl(this._localDataSource);

  @override
  Future<Result<void>> logReflection(EqReflectionEntry entry) async {
    try {
      final model = EqReflectionModel.fromEntity(entry);
      await _localDataSource.saveReflection(model);
      _reflectionStreamController.add(entry);
      return const Success(null);
    } catch (e) {
      return Error(EqReflectionFailure('Failed to log emotional reflection: $e'));
    }
  }

  @override
  Future<Result<EqReflectionEntry?>> getLatestReflection() async {
    try {
      final model = await _localDataSource.getLatestReflection();
      return Success(model);
    } catch (e) {
      return Error(EqReflectionFailure('Failed to fetch latest reflection: $e'));
    }
  }

  @override
  Future<Result<List<EqReflectionEntry>>> getReflectionHistory({int limit = 20}) async {
    try {
      final list = await _localDataSource.getReflectionHistory(limit: limit);
      return Success(list);
    } catch (e) {
      return Error(EqReflectionFailure('Failed to fetch reflection history: $e'));
    }
  }

  @override
  Stream<EqReflectionEntry?> watchLatestReflection() => _reflectionStreamController.stream;

  void dispose() {
    _reflectionStreamController.close();
  }
}
