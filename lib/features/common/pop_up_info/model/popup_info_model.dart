// lib/features/common/models/popup_info.dart
class PopupInfoModel {
  final bool visible;
  final String? status;
  final String? errorMessage;
  final String? errorTitle;

  const PopupInfoModel({
    this.visible = false,
    this.status,
    this.errorMessage,
    this.errorTitle,
  });

  PopupInfoModel copyWith({
    bool? visible,
    String? status,
    String? errorMessage,
    String? errorTitle,
  }) {
    return PopupInfoModel(
      visible: visible ?? this.visible,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      errorTitle: errorTitle ?? this.errorTitle,
    );
  }
}
