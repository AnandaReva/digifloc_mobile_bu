
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/features/common/model/popup_confirm_model.dart';
import 'package:flutter/material.dart';

class PopupConfirmLogic extends ChangeNotifier {
  PopupConfirmModel _popup = const PopupConfirmModel();

  PopupConfirmModel get popup => _popup;

  /// Tampilkan popup
  void show({
    String? title,
    String? message,
    String? status,
    String? confirmText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    _popup = _popup.copyWith(
      visible: true,
      title: title,
      message: message,
      status: status,
      confirmText: confirmText,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
    notifyListeners();
  }

  /// Sembunyikan popup
  void hide() {
    _popup = _popup.copyWith(visible: false);
    notifyListeners();
  }

  /// Konfirmasi
  void confirm() {
    Logger.debug("PopUpConfirmationLogic", " Confirm ");
    _popup.onConfirm?.call();
    hide();
  }

  /// Batal
  void cancel() {
    Logger.debug("PopUpConfirmationLogic", " Cancel ");
    _popup.onCancel?.call();
    hide();
  }
}
