import 'package:adapt_iq/core/error/failures.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:adapt_iq/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:adapt_iq/features/auth/domain/usecases/login_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLocalStorageService implements ILocalStorageService {
  final Map<String, Map<String, dynamic>> _data = {};

  @override
  Future<void> init() async {}

  @override
  Future<void> put<T>(String boxName, String key, T value) async {
    _data.putIfAbsent(boxName, () => {})[key] = value;
  }

  @override
  T? get<T>(String boxName, String key) {
    final box = _data[boxName];
    if (box == null) return null;
    return box[key] as T?;
  }

  @override
  List<T> getAll<T>(String boxName) {
    final box = _data[boxName];
    if (box == null) return [];
    return box.values.cast<T>().toList();
  }

  @override
  Future<void> delete(String boxName, String key) async {
    _data[boxName]?.remove(key);
  }

  @override
  Future<int> clear(String boxName) async {
    final count = _data[boxName]?.length ?? 0;
    _data[boxName]?.clear();
    return count;
  }

  @override
  int count(String boxName) => _data[boxName]?.length ?? 0;

  @override
  bool containsKey(String boxName, String key) => _data[boxName]?.containsKey(key) ?? false;

  @override
  Future<void> purgeAllData() async {
    _data.clear();
  }

  @override
  Map<String, int> getStorageMetrics() {
    return _data.map((k, v) => MapEntry(k, v.length));
  }

  @override
  bool get isAesEncrypted => true;

  @override
  String get encryptionAlgorithm => 'AES-256-CBC (Mock)';
}

void main() {
  late FakeLocalStorageService storage;
  late AuthLocalDataSource dataSource;
  late AuthRepositoryImpl repository;
  late SignUpUseCase signUpUseCase;
  late LoginUseCase loginUseCase;

  setUp(() {
    storage = FakeLocalStorageService();
    dataSource = AuthLocalDataSourceImpl(storage);
    repository = AuthRepositoryImpl(dataSource);
    signUpUseCase = SignUpUseCase(repository);
    loginUseCase = LoginUseCase(repository);
  });

  group('Auth Clean Architecture Tests', () {
    test('signUp should fail if email is invalid', () async {
      final result = await signUpUseCase(
        const SignUpParams(
          fullName: 'Test User',
          email: 'invalid-email',
          password: 'password123',
        ),
      );

      expect(result.isError, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
      expect(result.failureOrNull!.message, contains('valid email'));
    });

    test('signUp should succeed with valid credentials and store locally', () async {
      final result = await signUpUseCase(
        const SignUpParams(
          fullName: 'Test Architect',
          email: 'architect@test.local',
          password: 'securePassword123',
        ),
      );

      expect(result.isSuccess, isTrue);
      final user = result.dataOrNull!;
      expect(user.fullName, equals('Test Architect'));
      expect(user.email, equals('architect@test.local'));

      // Verify login works with these credentials
      final loginResult = await loginUseCase(
        const LoginParams(
          email: 'architect@test.local',
          password: 'securePassword123',
        ),
      );

      expect(loginResult.isSuccess, isTrue);
      expect(loginResult.dataOrNull!.id, equals(user.id));
    });

    test('login with wrong password should fail gracefully', () async {
      await signUpUseCase(
        const SignUpParams(
          fullName: 'Test User',
          email: 'user@test.local',
          password: 'correctPassword',
        ),
      );

      final loginResult = await loginUseCase(
        const LoginParams(
          email: 'user@test.local',
          password: 'wrongPassword',
        ),
      );

      expect(loginResult.isError, isTrue);
      expect(loginResult.failureOrNull!.message, contains('Invalid email/username or password'));
    });

    test('biometric login should succeed when profile exists', () async {
      final bioResult = await loginUseCase(
        const LoginParams(email: '', password: '', isBiometric: true),
      );

      expect(bioResult.isSuccess, isTrue);
      expect(bioResult.dataOrNull!.email, equals('architect@adaptiq.local'));
    });
  });
}
