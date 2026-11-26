import 'package:adapt_iq/core/utils/result.dart';
import 'package:equatable/equatable.dart';

/// Base UseCase contract following Clean Architecture principles.
/// Encapsulates isolated business rules and application operations.
abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Helper class for use cases that require no parameters.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
