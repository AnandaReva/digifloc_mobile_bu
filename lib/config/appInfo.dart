// lib/config/app_info.dart

class AppInfo {
  static const AppInfo _instance = AppInfo._internal();

  final String _appName;
  final String _appVersion;

  const AppInfo._internal()
      : _appName = "DigiFloc",
        _appVersion = "0.5.0"; // release,feature,commit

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


*/

  static String get getAppName => _instance._appName;
  static String get getAppVersion => _instance._appVersion;
}

/* @hunterrkiller
    call exp: AppInfo.getAppName 
*/
