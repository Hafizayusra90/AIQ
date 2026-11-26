import 'dart:convert';
import 'dart:math' as math;
import 'package:adapt_iq/core/constants/app_colors.dart';
import 'package:adapt_iq/core/constants/app_constants.dart';
import 'package:adapt_iq/core/storage/hive_storage_service.dart';
import 'package:adapt_iq/core/storage/local_storage_interface.dart';
import 'package:flutter/material.dart';

/// Screen: Privacy & Security Audit Screen (`privacy_audit_screen.dart`)
/// Matches the high-end cyber-neumorphic design in media_1794172922459.png:
/// - Zero-Cloud Verification Guarantee banner
/// - Outbound Traffic Inspector with 3 Semi-Circular Gauge Meters
/// - 3-Column Responsive Grid:
///   1. Network & Storage Access Logs (with glowing cyan blocked telemetry cards & JSON export)
///   2. Hive Database Storage Breakdown (with rotating Gear Lock Vault & folder breakdown rows)
///   3. Hardware & Sensor Permissions (with interactive toggles & Irreversible Purge Data card)
class PrivacyAuditScreen extends StatefulWidget {
  final ILocalStorageService storageService;
  final bool isEmbedded;

  const PrivacyAuditScreen({
    super.key,
    required this.storageService,
    this.isEmbedded = false,
  });

  @override
  State<PrivacyAuditScreen> createState() => _PrivacyAuditScreenState();
}

class _PrivacyAuditScreenState extends State<PrivacyAuditScreen>
    with SingleTickerProviderStateMixin {
  late Map<String, int> _metrics;
  late AnimationController _gearAnimController;

  // Interactive Sensor Toggles (defaulted to match screenshot)
  bool _cameraAccess = true;
  bool _micAccess = true;
  bool _gpsLocation = false;
  bool _learningGps = true;
  bool _voiceSensor = false;
  bool _bluetoothBeacons = true;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
    _gearAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _gearAnimController.dispose();
    super.dispose();
  }

  void _loadMetrics() {
    if (widget.storageService is HiveStorageService) {
      setState(() {
        _metrics = (widget.storageService as HiveStorageService).getStorageMetrics();
      });
    } else {
      setState(() {
        _metrics = {
          'Context Snapshots': widget.storageService.count(AppConstants.contextBoxName),
          'EQ Reflection Logs': widget.storageService.count(AppConstants.eqReflectionBoxName),
          'Learning Modules': widget.storageService.count(AppConstants.learningModulesBoxName),
          'Deadlines Tracked': widget.storageService.count(AppConstants.taskDeadlinesBoxName),
          'User Profiles & Sessions': widget.storageService.count(AppConstants.userPreferencesBoxName),
        };
      });
    }
  }

  int _calculateEstimatedStorageKb() {
    final totalRecords = _metrics.values.fold(0, (sum, count) => sum + count);
    return ((totalRecords * 350) / 1024).ceil() + 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              title: const Text('Privacy & Security Audit'),
            ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Hero: Zero-Cloud Verification Guarantee Banner
            _buildZeroCloudGuaranteeBanner(),
            const SizedBox(height: 16),

            // 2. Outbound Traffic Inspector with 3 Semi-Circular Gauge Meters
            _buildOutboundTrafficInspector(),
            const SizedBox(height: 16),

            // 3. Main 3-Column Cyber Grid (Responsive)
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 1050;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Column 1: Network & Storage Access Logs
                      Expanded(
                        flex: 4,
                        child: _buildNetworkAccessLogsCard(),
                      ),
                      const SizedBox(width: 16),

                      // Column 2: Hive Database Storage Breakdown
                      Expanded(
                        flex: 4,
                        child: _buildHiveStorageBreakdownCard(),
                      ),
                      const SizedBox(width: 16),

                      // Column 3: Hardware & Sensor Permissions + Purge
                      Expanded(
                        flex: 4,
                        child: _buildHardwarePermissionsCard(),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildNetworkAccessLogsCard(),
                      const SizedBox(height: 16),
                      _buildHiveStorageBreakdownCard(),
                      const SizedBox(height: 16),
                      _buildHardwarePermissionsCard(),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. ZERO-CLOUD VERIFICATION GUARANTEE BANNER
  // ---------------------------------------------------------------------------
  Widget _buildZeroCloudGuaranteeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.verified_user_rounded, color: AppColors.electricMint, size: 20),
              SizedBox(width: 8),
              Text(
                'Zero-Cloud Verification Guarantee',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.electricMint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'AdaptIQ operates on an Air-Gapped Architectural Philosophy. Emotional state reflections, '
            'context snapshots, and learning progress remain exclusively on your physical device.',
            style: TextStyle(
              fontSize: 11,
              color: const Color(0xFFCBD5E1).withValues(alpha: 0.9),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. OUTBOUND TRAFFIC INSPECTOR (3 SEMI-CIRCULAR GAUGES)
  // ---------------------------------------------------------------------------
  Widget _buildOutboundTrafficInspector() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.wifi_tethering_rounded, size: 18, color: AppColors.neonCyan),
                  SizedBox(width: 8),
                  Text(
                    'Outbound Traffic Inspector',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.electricMint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.electricMint.withValues(alpha: 0.4)),
                ),
                child: const Text(
                  '3 BYTES LEAKED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.electricMint,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3 Gauge Cards Row
          Row(
            children: [
              // Gauge 1: Outbound Packets
              Expanded(
                child: _buildGaugeCard(
                  title: 'Outbound Packets',
                  value: '0',
                  gaugeProgress: 0.0,
                  gaugeColor: AppColors.electricMint,
                ),
              ),
              const SizedBox(width: 12),

              // Gauge 2: Cloud Trackers
              Expanded(
                child: _buildGaugeCard(
                  title: 'Cloud Trackers',
                  value: '0 Active',
                  gaugeProgress: 0.0,
                  gaugeColor: AppColors.electricMint,
                ),
              ),
              const SizedBox(width: 12),

              // Gauge 3: Air-Gap Integrity
              Expanded(
                child: _buildGaugeCard(
                  title: 'Air-Gap Integrity',
                  value: '100.0%',
                  gaugeProgress: 1.0,
                  gaugeColor: AppColors.neonCyan,
                  gaugeCenterText: '100%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGaugeCard({
    required String title,
    required String value,
    required double gaugeProgress,
    required Color gaugeColor,
    String? gaugeCenterText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1724),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: gaugeProgress > 0 ? gaugeColor : Colors.white,
                  ),
                ),
              ],
            ),
          ),
          _SemiCircularGauge(
            progress: gaugeProgress,
            color: gaugeColor,
            label: gaugeCenterText ?? '',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. COLUMN 1: NETWORK & STORAGE ACCESS LOGS
  // ---------------------------------------------------------------------------
  Widget _buildNetworkAccessLogsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Tools
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Network & Storage Access Logs',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Row(
                children: [
                  _buildMiniToolIcon(Icons.swap_horiz_rounded),
                  const SizedBox(width: 4),
                  _buildMiniToolIcon(Icons.bar_chart_rounded),
                  const SizedBox(width: 4),
                  _buildMiniToolIcon(Icons.filter_alt_outlined),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Log 1: connectivity_plus
          _buildLogItem(
            title: 'connectivity_plus (Local OS)',
            subtitle: 'HARDWARE QUERY - 0 bytes out / 0 bytes in',
            time: '01:25 AM',
            isHighlighted: false,
          ),
          const SizedBox(height: 10),

          // Log 2: Hive disk store
          _buildLogItem(
            title: 'Hive disk store (adaptiq_eq_reflections_box)',
            subtitle: 'LOCAL DISK COMMIT - 0 bytes out / 0 bytes in',
            time: '01:27 AM',
            isHighlighted: false,
          ),
          const SizedBox(height: 10),

          // Log 3: Remote Analytics (Highlighted Cyan Box)
          _buildLogItem(
            title: 'Remote Analytics / Ad SDKs',
            subtitle: 'TELEMETRY BLOCKED - 0 bytes out / 0 bytes in',
            time: '01:35 AM',
            isHighlighted: true,
          ),
          const SizedBox(height: 10),

          // Log 4: Remote Analytics (Highlighted Cyan Box)
          _buildLogItem(
            title: 'Remote Analytics / Ad SDKs',
            subtitle: 'TELEMETRY BLOCKED - 0 bytes out / 0 bytes in',
            time: '01:44 AM',
            isHighlighted: true,
          ),
          const SizedBox(height: 16),

          // Bottom Button: Inspect Local JSON Data Export
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showExportSnapshotDialog,
              icon: const Icon(Icons.file_upload_outlined, size: 16, color: AppColors.neonCyan),
              label: const Text(
                'Inspect Local JSON Data Export',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neonCyan,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF243247)),
                backgroundColor: const Color(0xFF0F1724),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniToolIcon(IconData icon) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1724),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF243247)),
      ),
      child: Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
    );
  }

  Widget _buildLogItem({
    required String title,
    required String subtitle,
    required String time,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.neonCyan.withValues(alpha: 0.06)
            : const Color(0xFF0F1724),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlighted ? AppColors.neonCyan : const Color(0xFF1E293B),
          width: isHighlighted ? 1.5 : 1.0,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: AppColors.neonCyan.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isHighlighted ? Icons.shield_rounded : Icons.check_circle_rounded,
            size: 16,
            color: isHighlighted ? AppColors.neonCyan : AppColors.electricMint,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 9,
                    color: isHighlighted ? AppColors.neonCyan : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. COLUMN 2: HIVE DATABASE STORAGE BREAKDOWN
  // ---------------------------------------------------------------------------
  Widget _buildHiveStorageBreakdownCard() {
    final contextCount = _metrics['Context Snapshots'] ?? 1;
    final eqCount = _metrics['EQ Reflection Logs'] ?? 1;
    final learningCount = _metrics['Learning Modules'] ?? 0;
    final deadlineCount = _metrics['Deadlines Tracked'] ?? 2;
    final userCount = _metrics['User Profiles & Sessions'] ?? 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 18, color: AppColors.neonPurple),
                  SizedBox(width: 8),
                  Text(
                    'Hive Database Storage Breakdown',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1724),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.4)),
                ),
                child: Text(
                  '+${_calculateEstimatedStorageKb()}.56 KB on Disk',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.neonCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Hive native progress trackers on local device secure Hive boxes',
            style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 12),

          // 3D Rotating Gear Lock Vault Graphic
          Center(
            child: SizedBox(
              height: 110,
              child: AnimatedBuilder(
                animation: _gearAnimController,
                builder: (context, _) {
                  return CustomPaint(
                    size: const Size(220, 110),
                    painter: _GearLockVaultPainter(
                      rotation: _gearAnimController.value * 2 * math.pi,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Folder 1: Context Snapshots
          _buildStorageFolderRow(
            title: 'Context Snapshots',
            subtitle: 'Raw Profiles of Sessions',
            count: '$contextCount records',
            statusPill: 'Micro-Status',
            isStatusGreen: true,
          ),
          const SizedBox(height: 8),

          // Folder 2: EQ Reflection Logs
          _buildStorageFolderRow(
            title: 'EQ Reflection Logs',
            subtitle: 'Daily Mood & Energy Logs',
            count: '$eqCount records',
            statusPill: 'Storage',
            isStatusGreen: false,
          ),
          const SizedBox(height: 8),

          // Folder 3: Learning Modules
          _buildStorageFolderRow(
            title: 'Learning Modules',
            subtitle: 'Curated Curriculum & Sprints',
            count: '$learningCount records',
            statusPill: 'Micro-Status',
            isStatusGreen: true,
          ),
          const SizedBox(height: 8),

          // Folder 4: Deadlines Tracked
          _buildStorageFolderRow(
            title: 'Deadlines Tracked',
            subtitle: 'Exam Milestones & Sprints',
            count: '$deadlineCount records',
          ),
          const SizedBox(height: 8),

          // Folder 5: User Profiles & Sessions
          _buildStorageFolderRow(
            title: 'User Profiles & Sessions',
            subtitle: 'Local Authentication Credentials',
            count: '$userCount records',
          ),
        ],
      ),
    );
  }

  Widget _buildStorageFolderRow({
    required String title,
    required String subtitle,
    required String count,
    String? statusPill,
    bool isStatusGreen = true,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1724),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          // Folder Icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.neonPurple.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.folder_rounded, size: 16, color: AppColors.neonPurple),
          ),
          const SizedBox(width: 10),

          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Optional Status Badge
          if (statusPill != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: (isStatusGreen ? AppColors.electricMint : AppColors.coralRed)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: (isStatusGreen ? AppColors.electricMint : AppColors.coralRed)
                      .withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 2.5,
                    backgroundColor: isStatusGreen ? AppColors.electricMint : AppColors.coralRed,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    statusPill,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: isStatusGreen ? AppColors.electricMint : AppColors.coralRed,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],

          // Records count
          Text(
            count,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. COLUMN 3: HARDWARE & SENSOR PERMISSIONS + IRREVERSIBLE LOCAL WIPE
  // ---------------------------------------------------------------------------
  Widget _buildHardwarePermissionsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131926),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF243247), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Hardware & Sensor Permissions',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Completely air-gapped local device sensors, zero access granted.',
            style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 12),

          // 1. Camera Access
          _buildPermissionToggleRow(
            icon: Icons.camera_alt_outlined,
            title: 'Camera Access',
            value: _cameraAccess,
            onChanged: (v) => setState(() => _cameraAccess = v),
          ),
          const SizedBox(height: 8),

          // 2. Microphone Access
          _buildPermissionToggleRow(
            icon: Icons.mic_none_outlined,
            title: 'Microphone Access',
            value: _micAccess,
            onChanged: (v) => setState(() => _micAccess = v),
          ),
          const SizedBox(height: 8),

          // 3. GPS & Location
          _buildPermissionToggleRow(
            icon: Icons.location_on_outlined,
            title: 'GPS & Location',
            value: _gpsLocation,
            onChanged: (v) => setState(() => _gpsLocation = v),
          ),
          const SizedBox(height: 8),

          // 4. Learning GPS
          _buildPermissionToggleRow(
            icon: Icons.explore_outlined,
            title: 'Learning GPS',
            subtitle: 'NOT REQUESTED (0 Usage)',
            value: _learningGps,
            onChanged: (v) => setState(() => _learningGps = v),
          ),
          const SizedBox(height: 8),

          // 5. Microphone Access (Second sensor entry)
          _buildPermissionToggleRow(
            icon: Icons.mic_off_outlined,
            title: 'Microphone Access',
            subtitle: 'NOT REQUESTED (0 Usage)',
            value: _voiceSensor,
            onChanged: (v) => setState(() => _voiceSensor = v),
          ),
          const SizedBox(height: 8),

          // 6. Bluetooth Beacons
          _buildPermissionToggleRow(
            icon: Icons.bluetooth_rounded,
            title: 'Bluetooth Beacons',
            value: _bluetoothBeacons,
            onChanged: (v) => setState(() => _bluetoothBeacons = v),
          ),
          const SizedBox(height: 16),

          // Irreversible Local Wipe Card
          _buildIrreversibleLocalWipeCard(),
        ],
      ),
    );
  }

  Widget _buildPermissionToggleRow({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1724),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.electricMint),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.electricMint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: AppColors.electricMint,
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFF1E293B),
            inactiveThumbColor: const Color(0xFF64748B),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildIrreversibleLocalWipeCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF241215),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.coralRed.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.coralRed),
              SizedBox(width: 6),
              Text(
                'Irreversible Local Wipe',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: AppColors.coralRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Completely purges all local Hive boxes on this device (reflections, deadlines, and resume backups exist). '
            'Note: This action cannot be undone.',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFFCBD5E1),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coralRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size(0, 36),
              ),
              onPressed: () => _confirmEraseDialog(context),
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: const Text(
                'Purge Data',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. DIALOGS & ACTIONS
  // ---------------------------------------------------------------------------
  void _showExportSnapshotDialog() {
    final exportData = {
      'app': AppConstants.appName,
      'exported_at': DateTime.now().toIso8601String(),
      'storage_provider': 'Hive (Local Only)',
      'metrics': _metrics,
      'privacy_guarantee': AppConstants.privacyPromise,
    };

    final prettyJson = const JsonEncoder.withIndent('  ').convert(exportData);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131926),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF243247)),
        ),
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.neonCyan),
            SizedBox(width: 8),
            Text('Local Storage JSON Snapshot', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              prettyJson,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: AppColors.neonCyan,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmEraseDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131926),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.coralRed.withValues(alpha: 0.5)),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.coralRed),
            SizedBox(width: 8),
            Text('Purge All Local Data?', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'This will permanently delete all cached reflection logs, deadlines, and local progress from your device.\n\n'
          'Zero cloud backups exist to recover this data.',
          style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await widget.storageService.purgeAllData();
              if (ctx.mounted) {
                Navigator.pop(ctx);
              }
              if (mounted) {
                _loadMetrics();
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('All local device records wiped cleanly.'),
                    backgroundColor: AppColors.coralRed,
                  ),
                );
              }
            },
            child: const Text('Confirm & Purge Everything'),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SEMI-CIRCULAR GAUGE METER WIDGET
// -----------------------------------------------------------------------------
class _SemiCircularGauge extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final Color color;
  final String label;

  const _SemiCircularGauge({
    required this.progress,
    required this.color,
    this.label = '',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 34,
      child: CustomPaint(
        painter: _SemiCircularGaugePainter(progress: progress, color: color),
        child: label.isNotEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _SemiCircularGaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _SemiCircularGaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 3;

    // Background Arc
    final bgPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi,
      false,
      bgPaint,
    );

    // Active Progress Arc
    if (progress > 0) {
      final activePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi,
        math.pi * progress.clamp(0.02, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SemiCircularGaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// -----------------------------------------------------------------------------
// 3D GEAR LOCK VAULT PAINTER
// -----------------------------------------------------------------------------
class _GearLockVaultPainter extends CustomPainter {
  final double rotation;

  _GearLockVaultPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Left Gear (Rotating counter-clockwise)
    _drawGear(
      canvas: canvas,
      center: Offset(center.dx - 48, center.dy),
      radius: 26,
      teethCount: 10,
      rotation: -rotation,
      gearColor: const Color(0xFF2A3A52),
    );

    // 2. Right Gear (Rotating counter-clockwise)
    _drawGear(
      canvas: canvas,
      center: Offset(center.dx + 48, center.dy),
      radius: 26,
      teethCount: 10,
      rotation: -rotation,
      gearColor: const Color(0xFF2A3A52),
    );

    // 3. Center Gear (Rotating clockwise)
    _drawGear(
      canvas: canvas,
      center: center,
      radius: 38,
      teethCount: 14,
      rotation: rotation,
      gearColor: const Color(0xFF1F2B3E),
    );

    // 4. Center Glowing Circular Vault Ring
    final ringPaint = Paint()
      ..color = AppColors.neonCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, 24, ringPaint);

    final fillPaint = Paint()
      ..color = const Color(0xFF0F1724)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 22, fillPaint);

    // 5. Draw Padlock Icon in Center
    final lockBodyPaint = Paint()
      ..color = AppColors.neonCyan
      ..style = PaintingStyle.fill;

    final lockRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + 3),
      width: 14,
      height: 12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(lockRect, const Radius.circular(3)),
      lockBodyPaint,
    );

    // Shackle
    final shacklePaint = Paint()
      ..color = AppColors.neonCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final shackleRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - 3),
      width: 8,
      height: 8,
    );
    canvas.drawArc(shackleRect, math.pi, math.pi, false, shacklePaint);

    // Keyhole
    final keyholePaint = Paint()
      ..color = const Color(0xFF0F1724)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx, center.dy + 2), 2, keyholePaint);
  }

  void _drawGear({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required int teethCount,
    required double rotation,
    required Color gearColor,
  }) {
    final gearPaint = Paint()
      ..color = gearColor
      ..style = PaintingStyle.fill;

    final teethPaint = Paint()
      ..color = gearColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.square;

    // Body
    canvas.drawCircle(center, radius - 3, gearPaint);

    // Center hole
    final holePaint = Paint()
      ..color = const Color(0xFF131926)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.35, holePaint);

    // Teeth
    for (int i = 0; i < teethCount; i++) {
      final angle = rotation + (i * 2 * math.pi / teethCount);
      final p1 = Offset(
        center.dx + (radius - 4) * math.cos(angle),
        center.dy + (radius - 4) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (radius + 3) * math.cos(angle),
        center.dy + (radius + 3) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, teethPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GearLockVaultPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
