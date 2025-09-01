// lib/config/app_info.dart

class AppInfo {
  static final AppInfo _instance = AppInfo._internal();

  final String _appName;
  final String _appVersion;

  // Tambahkan variabel interval baru (private)
  final int _notificationCountInterval = 10;
  final int _notificationListInterval = 10;
  final int _pondListInterval = 10;

  AppInfo._internal()
    : _appName = "DigiFloc",
      _appVersion = "0.6.10"; // release,feature,commit

  /*      feature list :
        1 Auth
          - Login 
            Logic Done @hunterkiller 
          - Reset Password  
            Logic Done @hunterkiller 
          - Logout
            Done @hunterkiller

        2. Pond
          - Pond list @hunter killer
          - Pond detail @hunter killer

        3.  Schedule
          - Schedule list @hunter killer
          - delete schedule @somad
          - add schedule @miwk

        4.  Pond Activity
          - Pond Activity List list @hunter killer

        5.  Realtime Monitoring
          - Reltime monitoring  @hunter killer
          - notification @hunter killer

          6.  Realtime Notification
          - Reltime Notification count  @hunter killer
          - Reltime Notification list  @hunter killer
  */

  // Getter untuk App Info
  static String get getAppName => _instance._appName;
  static String get getAppVersion => _instance._appVersion;

  // ===========================
  // Getter untuk interval baru
  // ===========================
  static int get getNotificationCountInterval =>
      _instance._notificationCountInterval;

  static int get getNotificationListInterval =>
      _instance._notificationListInterval;

  static int get getPondListInterval => _instance._pondListInterval;

  // ===========================
  // Setter untuk interval baru
  // ===========================
}

/* @hunterrkiller
    call exp: AppInfo.getAppName 
    call exp: AppInfo.getNotificationCountInterval
    set  exp: AppInfo.setNotificationCountInterval = 30
*/
