// lib/features/common/models/popup_info.dart
class PopupInfo {
  final bool visible;
  final String? status;
  final String? errorMessage;
  final String? errorTitle;

  const PopupInfo({
    this.visible = false,
    this.status,
    this.errorMessage,
    this.errorTitle,
  });

  PopupInfo copyWith({
    bool? visible,
    String? status,
    String? errorMessage,
    String? errorTitle,
  }) {
    return PopupInfo(
      visible: visible ?? this.visible,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      errorTitle: errorTitle ?? this.errorTitle,
    );
  }
}
