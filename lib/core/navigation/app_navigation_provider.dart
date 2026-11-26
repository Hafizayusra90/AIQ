import 'package:flutter/material.dart';

/// Semantic enumeration for the primary top-level tabs of AdaptIQ.
enum AppTab {
  dashboard(label: 'Dashboard', icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard),
  learningQueue(label: 'Learning', icon: Icons.auto_awesome_motion_outlined, activeIcon: Icons.auto_awesome_motion),
  deadlines(label: 'Deadlines', icon: Icons.timer_outlined, activeIcon: Icons.timer),
  privacyAudit(label: 'Privacy', icon: Icons.shield_outlined, activeIcon: Icons.shield),
  settingsVault(label: 'Vault', icon: Icons.tune_outlined, activeIcon: Icons.tune);

  final String label;
  final IconData icon;
  final IconData activeIcon;

  const AppTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Central state manager for application-wide tab navigation and smooth transitions.
class AppNavigationProvider extends ChangeNotifier {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  int get currentIndex => _currentIndex;
  AppTab get currentTab => AppTab.values[_currentIndex];
  PageController get pageController => _pageController;

  void setTab(int index) {
    if (index < 0 || index >= AppTab.values.length || index == _currentIndex) {
      return;
    }
    _currentIndex = index;
    notifyListeners();

    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void navigateToTab(AppTab tab) {
    setTab(tab.index);
  }

  void onPageChanged(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
