import 'package:adapt_iq/core/navigation/app_navigation_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppNavigationProvider Tests', () {
    test('initial state should be Dashboard (tab 0)', () {
      final provider = AppNavigationProvider();

      expect(provider.currentIndex, equals(0));
      expect(provider.currentTab, equals(AppTab.dashboard));
    });

    test('setTab should change active tab and notify listeners', () {
      final provider = AppNavigationProvider();
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.setTab(AppTab.learningQueue.index);

      expect(provider.currentIndex, equals(1));
      expect(provider.currentTab, equals(AppTab.learningQueue));
      expect(notifyCount, equals(1));

      // Same tab should not trigger notification
      provider.setTab(1);
      expect(notifyCount, equals(1));
    });

    test('navigateToTab should update current tab correctly', () {
      final provider = AppNavigationProvider();

      provider.navigateToTab(AppTab.deadlines);
      expect(provider.currentIndex, equals(2));
      expect(provider.currentTab, equals(AppTab.deadlines));

      provider.navigateToTab(AppTab.privacyAudit);
      expect(provider.currentIndex, equals(3));
      expect(provider.currentTab, equals(AppTab.privacyAudit));

      provider.navigateToTab(AppTab.settingsVault);
      expect(provider.currentIndex, equals(4));
      expect(provider.currentTab, equals(AppTab.settingsVault));
    });

    test('invalid index should be safely ignored', () {
      final provider = AppNavigationProvider();

      provider.setTab(-1);
      expect(provider.currentIndex, equals(0));

      provider.setTab(99);
      expect(provider.currentIndex, equals(0));
    });
  });
}
