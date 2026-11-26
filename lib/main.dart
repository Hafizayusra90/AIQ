import 'package:adapt_iq/app_shell.dart';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/di/injection_container.dart';
import 'package:adapt_iq/core/navigation/app_navigation_provider.dart';
import 'package:adapt_iq/core/theme/app_theme.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/screens/home_screen.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/providers/eq_reflection_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Clean Architecture dependency graph & Hive local storage
  await ServiceLocator.instance.init();

  runApp(const AdaptIqApp());
}

class AdaptIqApp extends StatefulWidget {
  const AdaptIqApp({super.key});

  @override
  State<AdaptIqApp> createState() => _AdaptIqAppState();
}

class _AdaptIqAppState extends State<AdaptIqApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sl = ServiceLocator.instance;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => sl.createAuthProvider(),
        ),
        ChangeNotifierProvider<AppNavigationProvider>(
          create: (_) => sl.createAppNavigationProvider(),
        ),
        ChangeNotifierProvider<ContextEngineProvider>(
          create: (_) => sl.createContextEngineProvider(),
        ),
        ChangeNotifierProvider<EqReflectionProvider>(
          create: (_) => sl.createEqReflectionProvider(),
        ),
        ChangeNotifierProvider<AdaptiveLearningProvider>(
          create: (_) => sl.createAdaptiveLearningProvider(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final isDark = _themeMode == ThemeMode.dark ||
              (_themeMode == ThemeMode.system &&
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark);

          final authProvider = context.watch<AuthProvider>();

          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _themeMode,
            home: authProvider.isAuthenticated
                ? MainNavigationShell(
                    storageService: sl.storageService,
                    isDarkMode: isDark,
                    onToggleTheme: _toggleTheme,
                  )
                : HomeScreen(
                    onAuthenticated: () {},
                  ),
          );
        },
      ),
    );
  }
}
