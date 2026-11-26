import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/screens/dashboard_screen.dart';
import 'package:adapt_iq/screens/login_screen.dart';
import 'package:adapt_iq/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Screen 1: Home / Welcome Screen (`home_screen.dart`)
/// • App ka pehla landing page jab application open ho.
/// • AdaptIQ ka intro, logo, aur Zero-Biometric Privacy ka tagline.
/// • Do clear buttons: Log In aur Sign Up.
/// • Auto-check: Agar user pehle se logged in hai, toh direct Dashboard khul jayega.
class HomeScreen extends StatefulWidget {
  final VoidCallback? onAuthenticated;

  const HomeScreen({super.key, this.onAuthenticated});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-check: Agar user pehle se logged in hai toh direct Dashboard par redirect
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAutoLogin();
    });
  }

  void _checkAutoLogin() {
    final auth = context.read<AuthProvider>();
    if (auth.isAuthenticated) {
      _proceedToDashboard();
    }
  }

  void _proceedToDashboard() {
    if (widget.onAuthenticated != null) {
      widget.onAuthenticated!();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const DashboardScreen(),
        ),
      );
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(onLoginSuccess: _proceedToDashboard),
      ),
    );
  }

  void _navigateToSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SignUpScreen(onSignUpSuccess: _proceedToDashboard),
      ),
    );
  }

  Future<void> _handleQuickDemoUnlock() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.loginWithBiometrics();
    if (success && mounted) {
      _proceedToDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),

                  // 1. Cyber Glow Logo & Shield Icon
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.neonCyan.withValues(alpha: 0.12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonCyan.withValues(alpha: 0.25),
                              blurRadius: 36,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.neonCyan, AppColors.neonPurple],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.45),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.psychology,
                          color: Colors.black87,
                          size: 52,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 2. App Name & Title
                  Text(
                    AppConstants.appName,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.0,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 3. Zero-Biometric Privacy Tagline
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.electricMint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.electricMint.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user,
                          size: 15,
                          color: AppColors.electricMint,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Zero-Biometric Privacy • 100% Air-Gapped',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.electricMint,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Local-first adaptive learning engine. Your emotional telemetry and curriculum state never leave this device.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 4. Feature Highlights Cards
                  _buildFeatureBadge(
                    icon: Icons.shield_outlined,
                    iconColor: AppColors.electricMint,
                    title: 'Air-Gapped Architecture',
                    description: '0% telemetry, zero third-party analytics, 100% local Hive box persistence.',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureBadge(
                    icon: Icons.flash_on_outlined,
                    iconColor: AppColors.morningFocus,
                    title: 'Circadian-Adaptive Curriculum',
                    description: 'Dynamic 3-min micro-bites or 45-min deep architectural sprints matching your mood.',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 36),

                  // 5. Two Clear Buttons: Log In & Sign Up
                  ElevatedButton(
                    onPressed: _navigateToLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.login, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Log In to Local Vault',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  OutlinedButton(
                    onPressed: _navigateToSignUp,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? AppColors.neonCyan : AppColors.primary,
                      side: BorderSide(
                        color: isDark ? AppColors.neonCyan : AppColors.primary,
                        width: 1.5,
                      ),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_outlined, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Create New Local Account (Sign Up)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Local Biometric Demo Unlock
                  TextButton.icon(
                    onPressed: _handleQuickDemoUnlock,
                    icon: const Icon(Icons.fingerprint, size: 18, color: AppColors.electricMint),
                    label: const Text(
                      'Fast Demo Unlock with Biometrics',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.electricMint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBadge({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
