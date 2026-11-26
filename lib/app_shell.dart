import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/navigation/app_navigation_provider.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/screens/learning_queue_screen.dart';
import 'package:adapt_iq/features/context_engine/presentation/providers/context_engine_provider.dart';
import 'package:adapt_iq/features/context_engine/presentation/screens/task_deadline_manager_screen.dart';
import 'package:adapt_iq/features/dashboard/presentation/screens/dashboard_overview_tab.dart';
import 'package:adapt_iq/features/eq_reflection/presentation/screens/deep_check_in_screen.dart';
import 'package:adapt_iq/features/auth/domain/entities/user_profile.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/features/privacy_audit/presentation/screens/privacy_audit_screen.dart';
import 'package:adapt_iq/features/settings_vault/presentation/screens/settings_vault_screen.dart';
import 'package:adapt_iq/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Main navigation container unifying all core modules of AdaptIQ
/// into a production-grade Material 3 application flow.
class MainNavigationShell extends StatefulWidget {
  final ILocalStorageService storageService;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const MainNavigationShell({
    super.key,
    required this.storageService,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DashboardOverviewTab(),
      const LearningQueueScreen(),
      const TaskDeadlineManagerScreen(),
      PrivacyAuditScreen(
        storageService: widget.storageService,
        isEmbedded: true,
      ),
      SettingsVaultScreen(
        storageService: widget.storageService,
        onToggleTheme: widget.onToggleTheme,
        isDarkMode: widget.isDarkMode,
      ),
    ];
  }

  String _getTabSubtitle(AppTab tab) {
    switch (tab) {
      case AppTab.dashboard:
        return 'Overview & Context Recommendations';
      case AppTab.learningQueue:
        return 'Adapted Modules & Sprints';
      case AppTab.deadlines:
        return 'Exam Timers & Formula Sprints';
      case AppTab.privacyAudit:
        return '100% On-Device Local Hive Storage';
      case AppTab.settingsVault:
        return 'Air-Gapped Vault & Theme Settings';
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<AppNavigationProvider>();
    final contextProvider = context.watch<ContextEngineProvider>();
    final isOnline = contextProvider.isOnline;
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  AppConstants.appName,
                  style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    nav.currentTab.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryLight,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              _getTabSubtitle(nav.currentTab),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
        actions: [
          // Live Network Indicator Badge
          _buildNetworkPill(isOnline),
          const SizedBox(width: 8),

          // Logged-in User Profile Pill (Name & Initial)
          _buildUserProfilePill(user, isDark),
          const SizedBox(width: 4),

          // Theme Toggle
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode_outlined,
              size: 20,
            ),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),

          // Side Logout Option
          _buildLogoutButton(context, authProvider, user),
          const SizedBox(width: 8),
        ],
      ),
      body: PageView(
        controller: nav.pageController,
        onPageChanged: nav.onPageChanged,
        physics: const BouncingScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(left: 14, right: 14, bottom: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131926) : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? const Color(0xFF243247) : AppColors.lightCardBorder,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: NavigationBar(
            selectedIndex: nav.currentIndex,
            onDestinationSelected: nav.setTab,
            elevation: 0,
            height: 64,
            backgroundColor: Colors.transparent,
            indicatorColor: AppColors.neonPurple.withValues(alpha: isDark ? 0.25 : 0.15),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: AppTab.values.map((tab) {
              final isSelected = nav.currentIndex == tab.index;
              return NavigationDestination(
                icon: Icon(
                  isSelected ? tab.activeIcon : tab.icon,
                  color: isSelected
                      ? (isDark ? AppColors.neonCyan : AppColors.primary)
                      : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                  size: 22,
                ),
                label: tab.label,
                tooltip: tab.label,
              );
            }).toList(),
          ),
        ),
      ),
      floatingActionButton: nav.currentTab == AppTab.dashboard
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.neonPurple,
              foregroundColor: Colors.white,
              elevation: 8,
              icon: const Text('😊', style: TextStyle(fontSize: 16)),
              label: const Text(
                'Deep Check-In',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              onPressed: () => DeepCheckInScreen.navigate(context),
            )
          : null,
    );
  }

  Widget _buildNetworkPill(bool isOnline) {
    final color = isOnline ? AppColors.onlineSuccess : AppColors.offlineWarning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            isOnline ? 'Online' : 'Offline Mode',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfilePill(UserProfile? user, bool isDark) {
    final name = (user?.fullName.isNotEmpty == true) ? user!.fullName : 'Architect';
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'A';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.neonPurple.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: AppColors.neonPurple,
            child: Text(
              initial,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider authProvider, UserProfile? user) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.coralRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.coralRed.withValues(alpha: 0.3)),
      ),
      child: IconButton(
        icon: const Icon(Icons.logout_rounded, color: AppColors.coralRed, size: 19),
        tooltip: 'Logout (${user?.fullName ?? "User"})',
        visualDensity: VisualDensity.compact,
        onPressed: () => _confirmLogout(context, authProvider, user?.fullName),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider authProvider, String? userName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.logout_rounded, color: AppColors.coralRed),
              SizedBox(width: 10),
              Text('Confirm Logout'),
            ],
          ),
          content: Text(
            'Are you sure you want to log out, ${userName ?? "Architect"}?\n\n'
            'All your study streaks, reflections, and progress remain 100% safely encrypted in local Hive storage.',
            style: const TextStyle(fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coralRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      }
    }
  }
}
