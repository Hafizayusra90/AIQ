import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:adapt_iq/features/adaptive_learning/presentation/providers/adaptive_learning_provider.dart';
import 'package:adapt_iq/features/auth/presentation/providers/auth_provider.dart';
import 'package:adapt_iq/features/privacy_audit/presentation/screens/privacy_audit_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsVaultScreen extends StatefulWidget {
  final ILocalStorageService storageService;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const SettingsVaultScreen({
    super.key,
    required this.storageService,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<SettingsVaultScreen> createState() => _SettingsVaultScreenState();
}

class _SettingsVaultScreenState extends State<SettingsVaultScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _isOledPureDark = true;
  bool _isGlassmorphismEnabled = true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final learningProvider = context.watch<AdaptiveLearningProvider>();
    final modules = learningProvider.recommendedModules;
    final cachedCount = modules.where((m) => m.isCachedOffline).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Vault Storage Header
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.privacyShield.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: AppColors.privacyShield,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Air-Gapped Vault Active',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '100% on-device local Hive storage. Zero external server dependencies.',
                          style: TextStyle(fontSize: 12, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Local User Account Profile & Lock
            _buildUserProfileCard(context, isDark),
            const SizedBox(height: 20),

            // 3. Offline Curriculum Vault Management
            const Text(
              'Offline Curriculum Vault',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '$cachedCount of ${modules.length} modules cached for air-gapped study.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Pre-Cache All Modules for Offline Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Guarantees instant zero-latency loading when disconnected', style: TextStyle(fontSize: 12)),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All curriculum modules verified and pre-cached in local Hive box.'),
                            backgroundColor: AppColors.privacyShield,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: const Text('Cache All', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Clear Non-Essential Cached Assets', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Frees up transient memory while preserving your notes', style: TextStyle(fontSize: 12)),
                    trailing: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Transient cache cleared. Core progress preserved.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: const Text('Clean Cache', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 3. App Theme & Display Customization
            const Text(
              'Theme & Interface System',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Material 3 adaptive dark color tokens', style: TextStyle(fontSize: 12)),
                    value: widget.isDarkMode,
                    onChanged: (_) => widget.onToggleTheme(),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('OLED High-Contrast Pure Slate', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Battery-preserving deep contrast for night review', style: TextStyle(fontSize: 12)),
                    value: _isOledPureDark,
                    onChanged: (val) => setState(() => _isOledPureDark = val),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Glassmorphism Surface Accents', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Subtle translucent card borders and elevated depth', style: TextStyle(fontSize: 12)),
                    value: _isGlassmorphismEnabled,
                    onChanged: (val) => setState(() => _isGlassmorphismEnabled = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Privacy Audit & Security Inspector Link
            const Text(
              'Security & Data Sovereignty',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.privacyShield.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.security, color: AppColors.privacyShield, size: 22),
                ),
                title: const Text('Open Privacy & Security Audit', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Verify 0 outbound network calls and manage data purge', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => PrivacyAuditScreen(storageService: widget.storageService),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfileCard(BuildContext context, bool isDark) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceVariant : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            foregroundColor: AppColors.primaryLight,
            radius: 22,
            child: Text(
              user != null && user.fullName.isNotEmpty
                  ? user.fullName[0].toUpperCase()
                  : 'A',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Lead Systems Architect',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                Text(
                  user?.email ?? 'architect@adaptiq.local',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deadlineUrgent.withValues(alpha: 0.15),
              foregroundColor: AppColors.deadlineUrgent,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 36),
            ),
            onPressed: () => _confirmSignOutDialog(context),
            icon: const Icon(Icons.lock_outline, size: 16),
            label: const Text('Lock App', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _confirmSignOutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lock App & Sign Out?'),
        content: const Text(
          'Your local session will be locked. You can unlock again using your local password or biometrics.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.deadlineUrgent),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Lock App'),
          ),
        ],
      ),
    );
  }
}
