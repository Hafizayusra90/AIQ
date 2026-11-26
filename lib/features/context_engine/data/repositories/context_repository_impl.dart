import 'dart:async';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/error/failures.dart';
import 'package:adapt_iq/core/network/network_info.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:adapt_iq/features/context_engine/data/datasources/context_local_datasource.dart';
import 'package:adapt_iq/features/context_engine/data/models/context_state_model.dart';
import 'package:adapt_iq/features/context_engine/data/models/task_deadline_model.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/context_state.dart';
import 'package:adapt_iq/features/context_engine/domain/entities/task_deadline.dart';
import 'package:adapt_iq/features/context_engine/domain/repositories/context_repository.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/determine_study_mode_usecase.dart';

class ContextRepositoryImpl implements ContextRepository {
  final NetworkInfo _networkInfo;
  final ContextLocalDataSource _localDataSource;
  final DetermineStudyModeUseCase _determineStudyModeUseCase;
  final StreamController<ContextState> _contextStreamController =
      StreamController<ContextState>.broadcast();

  StreamSubscription<bool>? _networkSubscription;

  ContextRepositoryImpl({
    required NetworkInfo networkInfo,
    required ContextLocalDataSource localDataSource,
    required DetermineStudyModeUseCase determineStudyModeUseCase,
  })  : _networkInfo = networkInfo,
        _localDataSource = localDataSource,
        _determineStudyModeUseCase = determineStudyModeUseCase {
    _initStream();
  }

  void _initStream() {
    _networkSubscription = _networkInfo.onConnectivityChanged.listen((_) {
      evaluateCurrentContext().then((result) {
        result.when(
          onSuccess: (state) => _contextStreamController.add(state),
          onError: (_) {},
        );
      });
    });
  }

  @override
  Future<Result<ContextState>> evaluateCurrentContext() async {
    try {
      final now = DateTime.now();
      final timePeriod = _resolveTimePeriod(now.hour);
      final isOnline = await _networkInfo.isConnected;
      final networkDesc = await _networkInfo.connectionTypeDescription;

      final deadlines = await _localDataSource.getDeadlines();
      final activeDeadlines = deadlines.where((d) => !d.isCompleted && !d.isOverdue).toList();

      TaskDeadline? nearestDeadline;
      if (activeDeadlines.isNotEmpty) {
        nearestDeadline = activeDeadlines.first;
      }

      final studyModeResult = _determineStudyModeUseCase.execute(
        period: timePeriod,
        isOnline: isOnline,
        nearestDeadline: nearestDeadline,
      );

      final state = ContextState(
        timePeriod: timePeriod,
        isOnline: isOnline,
        networkTypeDescription: networkDesc,
        nearestDeadline: nearestDeadline,
        recommendedStudyMode: studyModeResult.mode,
        recommendationRationale: studyModeResult.rationale,
        timestamp: now,
      );

      // Persist to local Hive cache for offline instant resumption
      await _localDataSource.cacheContextState(ContextStateModel.fromEntity(state));

      return Success(state);
    } catch (e) {
      return Error(ContextEngineFailure('Failed to evaluate context: $e'));
    }
  }

  @override
  Future<Result<List<TaskDeadline>>> getTaskDeadlines() async {
    try {
      final deadlines = await _localDataSource.getDeadlines();
      return Success(deadlines);
    } catch (e) {
      return Error(StorageFailure('Failed to retrieve task deadlines: $e'));
    }
  }

  @override
  Future<Result<void>> saveTaskDeadline(TaskDeadline deadline) async {
    try {
      await _localDataSource.saveDeadline(TaskDeadlineModel.fromEntity(deadline));
      await evaluateCurrentContext();
      return const Success(null);
    } catch (e) {
      return Error(StorageFailure('Failed to save task deadline: $e'));
    }
  }

  @override
  Future<Result<void>> deleteTaskDeadline(String id) async {
    try {
      await _localDataSource.deleteDeadline(id);
      await evaluateCurrentContext();
      return const Success(null);
    } catch (e) {
      return Error(StorageFailure('Failed to delete task deadline: $e'));
    }
  }

  @override
  Stream<ContextState> watchContextState() => _contextStreamController.stream;

  TimeOfDayPeriod _resolveTimePeriod(int hour) {
    if (hour >= AppConstants.morningFocusStartHour && hour < AppConstants.middayMomentumStartHour) {
      return TimeOfDayPeriod.morningFocus;
    } else if (hour >= AppConstants.middayMomentumStartHour && hour < AppConstants.eveningReviewStartHour) {
      return TimeOfDayPeriod.middayMomentum;
    } else if (hour >= AppConstants.eveningReviewStartHour && hour < AppConstants.nightMicroStartHour) {
      return TimeOfDayPeriod.eveningReview;
    } else {
      return TimeOfDayPeriod.nightRestorative;
    }
  }

  void dispose() {
    _networkSubscription?.cancel();
    _contextStreamController.close();
  }
}
