// lib/features/common/models/popup_confirm.dart
import 'package:flutter/material.dart';

class PopupConfirmModel {
  final bool visible;
  final String? title;
  final String? message;
  final String? status;
  final String? confirmText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const PopupConfirmModel({
    this.visible = false,
    this.title,
    this.message,
    this.status,
    this.confirmText,
    this.onConfirm,
    this.onCancel,
  });

  PopupConfirmModel copyWith({
    bool? visible,
    String? title,
    String? message,
    String? status,
    String? confirmText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return PopupConfirmModel(
      visible: visible ?? this.visible,
      title: title ?? this.title,
      message: message ?? this.message,
      status: status ?? this.status,
      confirmText: confirmText ?? this.confirmText,
      onConfirm: onConfirm ?? this.onConfirm,
      onCancel: onCancel ?? this.onCancel,
    );
  }
}
