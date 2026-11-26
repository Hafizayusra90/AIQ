import 'package:adapt_iq/core/error/failures.dart';
import 'package:adapt_iq/core/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result Type Pattern Tests', () {
    test('Success should hold data and return true for isSuccess', () {
      const result = Success<int>(42);

      expect(result.isSuccess, isTrue);
      expect(result.isError, isFalse);
      expect(result.dataOrNull, equals(42));
      expect(result.failureOrNull, isNull);

      final val = result.when(
        onSuccess: (data) => data * 2,
        onError: (_) => -1,
      );
      expect(val, equals(84));
    });

    test('Error should hold failure and return true for isError', () {
      const result = Error<int>(StorageFailure('Disk read failed'));

      expect(result.isSuccess, isFalse);
      expect(result.isError, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.failureOrNull, isA<StorageFailure>());

      final val = result.when(
        onSuccess: (_) => 'ok',
        onError: (f) => f.message,
      );
      expect(val, equals('Disk read failed'));
    });
  });
}
