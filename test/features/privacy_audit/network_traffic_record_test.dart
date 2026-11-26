import 'package:adapt_iq/features/privacy_audit/domain/entities/network_traffic_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NetworkTrafficRecord Entity Tests', () {
    test('should instantiate with default zero bytes and airGapped status', () {
      final record = NetworkTrafficRecord(
        id: 'rec_01',
        timestamp: DateTime(2026, 1, 1),
        destination: 'connectivity_plus',
        status: TrafficSecurityStatus.airGapped,
        detail: 'Hardware query only',
      );

      expect(record.bytesSent, equals(0));
      expect(record.bytesReceived, equals(0));
      expect(record.status.isSecure, isTrue);
      expect(record.status.label, contains('0 Bytes'));
    });
  });
}
