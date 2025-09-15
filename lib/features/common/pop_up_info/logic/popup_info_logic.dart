//lib/features/common/presentation/logic/popup_info_logic.dart

import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/model/popup_info_model.dart';
import 'package:digifloc_mobile_service/core/config/app_theme.dart';

class PopupInfoLogic {
  final PopupInfoModel popupInfo;

  PopupInfoLogic(this.popupInfo);

  Property getProperty() {
    switch (popupInfo.status) {
      case "success":
        return Property(color: AppTheme.successColor, icon: Icons.check_circle);
      case "error":
        return Property(color: AppTheme.dangerColor , icon: Icons.error);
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
