// lib/core/config/app_constants.dart

class AppConstants {
  // =================== APP INFO =================== //
  static const String appName = "DigiFloc";
  static const String appVersion = "0.6.29"; // release.feature.commit

  // =================== OTHERS ====================//
  static const String defaultTimezone = "Asia/Jakarta";

  // =================== INTERVAL CONFIG =================== //
  static const Duration notificationCountInterval = Duration(seconds: 10);
  static const Duration notificationListInterval = Duration(seconds: 10);
  static const Duration pondListInterval = Duration(seconds: 10);
  // ===================  =================== //

  static const int intAsNull = -9999;
  static const double doubleAsNull = -9999.99;







  /*
    1. Auth
       - Login (Done @hunterkiller) 
       - Reset Password (Done @hunterkiller) 
       - Logout (Done @hunterkiller)

    2. Pond
       - Pond list (@hunterkiller)
       - Pond detail (@hunterkiller)

    3. Schedule
       - Schedule list (@hunterkiller)
       - Delete schedule (@somad)
       - Add schedule (@miwk)

    4. Pond Activity
       - Pond Activity List (@hunterkiller)

    5. Realtime Monitoring
       - Realtime monitoring (@hunterkiller)
       - Notification (@hunterkiller)

    6. Realtime Notification
       - Notification count (@hunterkiller)
       - Notification list (@hunterkiller)
  */
}
