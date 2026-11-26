import 'package:equatable/equatable.dart';

/// Base Failure class for Clean Architecture domain and data layer operations.
abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Failure representing local Hive or SQLite persistence errors.
class StorageFailure extends Failure {
  const StorageFailure(super.message, {super.code});
}

/// Failure representing context engine sensing or calculation issues.
class ContextEngineFailure extends Failure {
  const ContextEngineFailure(super.message, {super.code});
}

/// Failure representing EQ reflection logging or parsing errors.
class EqReflectionFailure extends Failure {
  const EqReflectionFailure(super.message, {super.code});
}

/// Failure representing adaptive curriculum recommendation issues.
class AdaptiveLearningFailure extends Failure {
  const AdaptiveLearningFailure(super.message, {super.code});
}

/// Failure for input validation errors.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
