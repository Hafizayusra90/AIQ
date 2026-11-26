import 'package:adapt_iq/core/navigation/app_navigation_provider.dart';
import 'package:adapt_iq/core/network/network_info.dart';
import 'package:adapt_iq/core/storage/hive_storage_service.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/adaptive_learning/data/datasources/learning_local_datasource.dart';
import 'package:adapt_iq/features/adaptive_learning/data/repositories/adaptive_learning_repository_impl.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/repositories/adaptive_learning_repository.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/usecases/get_recommended_modules_usecase.dart';
import 'package:adapt_iq/features/adaptive_learning/domain/usecases/update_module_progress_usecase.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:adapt_iq/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:adapt_iq/features/auth/domain/repositories/auth_repository.dart';
import 'package:adapt_iq/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/login_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/logout_usecase.dart';
import 'package:adapt_iq/features/auth/domain/usecases/signup_usecase.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/features/context_engine/data/datasources/context_local_datasource.dart';
import 'package:adapt_iq/features/context_engine/data/repositories/context_repository_impl.dart';
import 'package:adapt_iq/features/context_engine/domain/repositories/context_repository.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/determine_study_mode_usecase.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/get_current_context_usecase.dart';
import 'package:adapt_iq/features/context_engine/domain/usecases/manage_deadlines_usecase.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/eq_reflection/data/datasources/eq_local_datasource.dart';
import 'package:adapt_iq/features/eq_reflection/data/repositories/eq_reflection_repository_impl.dart';
import 'package:adapt_iq/features/eq_reflection/domain/repositories/eq_reflection_repository.dart';
import 'package:adapt_iq/features/eq_reflection/domain/usecases/get_latest_reflection_usecase.dart';
import 'package:adapt_iq/features/eq_reflection/domain/usecases/get_reflection_history_usecase.dart';
import 'package:adapt_iq/features/eq_reflection/domain/usecases/save_reflection_usecase.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';

class ServiceLocator {
  ServiceLocator._();
  static final ServiceLocator instance = ServiceLocator._();

  late final ILocalStorageService storageService;
  late final NetworkInfo networkInfo;

  // Repositories
  late final AuthRepository authRepository;
  late final ContextRepository contextRepository;
  late final EqReflectionRepository eqReflectionRepository;
  late final AdaptiveLearningRepository adaptiveLearningRepository;

  // Use Cases
  late final LoginUseCase loginUseCase;
  late final SignUpUseCase signUpUseCase;
  late final LogoutUseCase logoutUseCase;
  late final GetCurrentUserUseCase getCurrentUserUseCase;

  late final GetCurrentContextUseCase getCurrentContextUseCase;
  late final DetermineStudyModeUseCase determineStudyModeUseCase;
  late final ManageDeadlinesUseCase manageDeadlinesUseCase;

  late final SaveReflectionUseCase saveReflectionUseCase;
  late final GetLatestReflectionUseCase getLatestReflectionUseCase;
  late final GetReflectionHistoryUseCase getReflectionHistoryUseCase;

  late final GetRecommendedModulesUseCase getRecommendedModulesUseCase;
  late final UpdateModuleProgressUseCase updateModuleProgressUseCase;

  Future<void> init() async {
    // 1. Core Services
    storageService = HiveStorageService();
    await storageService.init();

    networkInfo = NetworkInfoImpl();

    // 2. Data Sources
    final authLocalDataSource = AuthLocalDataSourceImpl(storageService);
    final contextLocalDataSource = ContextLocalDataSourceImpl(storageService);
    final eqLocalDataSource = EqLocalDataSourceImpl(storageService);
    final learningLocalDataSource = LearningLocalDataSourceImpl(storageService);

    // 3. Pure Domain Rules
    determineStudyModeUseCase = DetermineStudyModeUseCase();

    // 4. Repositories
    authRepository = AuthRepositoryImpl(authLocalDataSource);

    contextRepository = ContextRepositoryImpl(
      networkInfo: networkInfo,
      localDataSource: contextLocalDataSource,
      determineStudyModeUseCase: determineStudyModeUseCase,
    );

    eqReflectionRepository = EqReflectionRepositoryImpl(eqLocalDataSource);

    adaptiveLearningRepository = AdaptiveLearningRepositoryImpl(learningLocalDataSource);

    // 5. Use Cases
    loginUseCase = LoginUseCase(authRepository);
    signUpUseCase = SignUpUseCase(authRepository);
    logoutUseCase = LogoutUseCase(authRepository);
    getCurrentUserUseCase = GetCurrentUserUseCase(authRepository);

    getCurrentContextUseCase = GetCurrentContextUseCase(contextRepository);
    manageDeadlinesUseCase = ManageDeadlinesUseCase(contextRepository);

    saveReflectionUseCase = SaveReflectionUseCase(eqReflectionRepository);
    getLatestReflectionUseCase = GetLatestReflectionUseCase(eqReflectionRepository);
    getReflectionHistoryUseCase = GetReflectionHistoryUseCase(eqReflectionRepository);

    getRecommendedModulesUseCase = GetRecommendedModulesUseCase(adaptiveLearningRepository);
    updateModuleProgressUseCase = UpdateModuleProgressUseCase(adaptiveLearningRepository);
  }

  // Provider Factories
  AuthProvider createAuthProvider() {
    return AuthProvider(
      loginUseCase: loginUseCase,
      signUpUseCase: signUpUseCase,
      logoutUseCase: logoutUseCase,
      getCurrentUserUseCase: getCurrentUserUseCase,
    );
  }

  AppNavigationProvider createAppNavigationProvider() {
    return AppNavigationProvider();
  }

  ContextEngineProvider createContextEngineProvider() {
    return ContextEngineProvider(
      getCurrentContextUseCase: getCurrentContextUseCase,
      manageDeadlinesUseCase: manageDeadlinesUseCase,
      repository: contextRepository,
    );
  }

  EqReflectionProvider createEqReflectionProvider() {
    return EqReflectionProvider(
      saveReflectionUseCase: saveReflectionUseCase,
      getLatestReflectionUseCase: getLatestReflectionUseCase,
      getReflectionHistoryUseCase: getReflectionHistoryUseCase,
      repository: eqReflectionRepository,
    );
  }

  AdaptiveLearningProvider createAdaptiveLearningProvider() {
    return AdaptiveLearningProvider(
      getRecommendedModulesUseCase: getRecommendedModulesUseCase,
      updateProgressUseCase: updateModuleProgressUseCase,
    );
  }
}
