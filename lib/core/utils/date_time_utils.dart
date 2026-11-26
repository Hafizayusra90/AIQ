import 'package:intl/intl.dart';

/// Utility methods for formatting timestamps and calculating deadline intervals.
class DateTimeUtils {
  DateTimeUtils._();

  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM d, hh:mm a');

  static String formatTime(DateTime dateTime) => _timeFormat.format(dateTime);
  static String formatDate(DateTime dateTime) => _dateFormat.format(dateTime);
  static String formatDateTime(DateTime dateTime) => _dateTimeFormat.format(dateTime);

  /// Calculates a human-readable remaining time string.
  static String formatRemainingTime(DateTime targetDate) {
    final now = DateTime.now();
    final difference = targetDate.difference(now);

    if (difference.isNegative) {
      return 'Past Deadline';
    }

    if (difference.inDays > 0) {
      final days = difference.inDays;
      final hours = difference.inHours % 24;
      return '${days}d ${hours}h left';
    } else if (difference.inHours > 0) {
      final hours = difference.inHours;
      final minutes = difference.inMinutes % 60;
      return '${hours}h ${minutes}m left';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m left';
    } else {
      return 'Due very soon';
    }
  }

  /// Calculates urgency level score from 0.0 (far away) to 1.0 (imminent).
  static double calculateUrgencyRatio(DateTime targetDate, {int maxHoursWindow = 72}) {
    final now = DateTime.now();
    final remainingHours = targetDate.difference(now).inHours;

    if (remainingHours <= 0) return 1.0;
    if (remainingHours >= maxHoursWindow) return 0.0;

    return (1.0 - (remainingHours / maxHoursWindow)).clamp(0.0, 1.0);
  }
}
