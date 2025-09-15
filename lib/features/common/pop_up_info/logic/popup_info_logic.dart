import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/model/popup_info_model.dart';
import 'package:digifloc_mobile_service/core/config/app_theme.dart';

class PopupInfoLogic extends ChangeNotifier {
  PopupInfoModel _popupInfo = const PopupInfoModel(visible: false);

  PopupInfoModel get popupInfo => _popupInfo;

  /// Tampilkan popup
  void show({
    required String status,
    String? title,
    String? message,
  }) {
    _popupInfo = PopupInfoModel(
      visible: true,
      status: status,
      errorTitle: title,
      errorMessage: message,
    );
    notifyListeners();
  }

  /// Sembunyikan popup
  void hide() {
    _popupInfo = _popupInfo.copyWith(visible: false);
    notifyListeners();
  }

  /// Mapping warna + ikon berdasarkan status
  Property getProperty() {
    switch (_popupInfo.status) {
      case "success":
        return Property(color: AppTheme.successColor, icon: Icons.check_circle);
      case "error":
        return Property(color: AppTheme.dangerColor, icon: Icons.error);
      case "info":
        return Property(color: Colors.blue, icon: Icons.info);
      case "warning":
        return Property(color: Colors.orange, icon: Icons.warning);
      default:
        return Property(color: Colors.grey, icon: Icons.help_outline);
    }
  }
}

class Property {
  final Color color;
  final IconData icon;

  Property({required this.color, required this.icon});
}
