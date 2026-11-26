import 'package:equatable/equatable.dart';

enum TrafficSecurityStatus {
  airGapped(label: 'AIR-GAPPED (0 Bytes)', isSecure: true),
  localDiskOnly(label: 'LOCAL DISK I/O ONLY', isSecure: true),
  telemetryBlocked(label: 'TELEMETRY REJECTED', isSecure: true);

  final String label;
  final bool isSecure;
  const TrafficSecurityStatus({required this.label, required this.isSecure});
}

/// Represents an on-device network/packet audit log verifying zero outbound data leaks.
class NetworkTrafficRecord extends Equatable {
  final String id;
  final DateTime timestamp;
  final String destination;
  final int bytesSent;
  final int bytesReceived;
  final TrafficSecurityStatus status;
  final String detail;

  const NetworkTrafficRecord({
    required this.id,
    required this.timestamp,
    required this.destination,
    this.bytesSent = 0,
    this.bytesReceived = 0,
    required this.status,
    required this.detail,
  });

  @override
  List<Object?> get props => [
        id,
        timestamp,
        destination,
        bytesSent,
        bytesReceived,
        status,
        detail,
      ];
}
