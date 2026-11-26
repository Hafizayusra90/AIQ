/// Application-wide constants for AdaptIQ.
class AppConstants {
  AppConstants._();

  static const String appName = 'AdaptIQ';
  static const String appSubtitle = 'Privacy-First Adaptive Learning Platform';
  static const String appVersion = '1.0.0';

  // Hive Box Names (Zero-Cloud, 100% Local Device Storage)
  static const String contextBoxName = 'adaptiq_context_box';
  static const String eqReflectionBoxName = 'adaptiq_eq_reflections_box';
  static const String learningModulesBoxName = 'adaptiq_learning_modules_box';
  static const String taskDeadlinesBoxName = 'adaptiq_task_deadlines_box';
  static const String userPreferencesBoxName = 'adaptiq_user_preferences_box';

  // Privacy Statement Key
  static const String privacyPromise =
      'Zero Cloud Sync. Zero Biometrics. All emotional and contextual metrics '
      'are processed on-device and stored exclusively in local encrypted storage.';

  // Time boundaries (24-hour format)
  static const int morningFocusStartHour = 6;
  static const int middayMomentumStartHour = 12;
  static const int eveningReviewStartHour = 18;
  static const int nightMicroStartHour = 22;

  // Deadline threshold limits
  static const int highUrgencyHoursThreshold = 24;
  static const int mediumUrgencyHoursThreshold = 72;
}
