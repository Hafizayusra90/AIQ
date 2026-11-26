import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/login_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/logout_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final SignUpUseCase _signUpUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  UserProfile? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({
    required LoginUseCase loginUseCase,
    required SignUpUseCase signUpUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
  })  : _loginUseCase = loginUseCase,
        _signUpUseCase = signUpUseCase,
        _logoutUseCase = logoutUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase {
    checkInitialAuth();
  }

  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> checkInitialAuth() async {
    _isLoading = true;
    notifyListeners();

    final result = await _getCurrentUserUseCase();
    result.when(
      onSuccess: (user) {
        _currentUser = user;
      },
      onError: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _loginUseCase(
      LoginParams(email: email, password: password),
    );

    bool isSuccess = false;
    result.when(
      onSuccess: (user) {
        _currentUser = user;
        isSuccess = true;
      },
      onError: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

  Future<bool> loginWithBiometrics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _loginUseCase(
      const LoginParams(email: '', password: '', isBiometric: true),
    );

    bool isSuccess = false;
    result.when(
      onSuccess: (user) {
        _currentUser = user;
        isSuccess = true;
      },
      onError: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _signUpUseCase(
      SignUpParams(
        fullName: fullName,
        email: email,
        password: password,
      ),
    );

    bool isSuccess = false;
    result.when(
      onSuccess: (user) {
        _currentUser = user;
        isSuccess = true;
      },
      onError: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _logoutUseCase();
    _currentUser = null;

    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
