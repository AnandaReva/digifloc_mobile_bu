// lib/config/config.dart

class Config {
  static final Config _instance = Config._internal();

  // Variabel interval (private)
  final int _notificationCountInterval;
  final int _notificationListInterval;
  final int _pondListInterval;

  Config._internal()
    : _notificationCountInterval = 10,
      _notificationListInterval = 10,
      _pondListInterval = 10;

  // ===========================
  // Getter
  // ===========================
  static int get getNotificationCountInterval =>
      _instance._notificationCountInterval;

  static int get getNotificationListInterval =>
      _instance._notificationListInterval;

  static int get getPondListInterval => _instance._pondListInterval;
}

/* @hunterrkiller
    call exp: Config.getNotificationCountInterval
    call exp: Config.getNotificationListInterval
    call exp: Config.getPondListInterval
    
 
*/
