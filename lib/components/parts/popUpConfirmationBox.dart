import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:flutter/material.dart';

class PopUpConfirmationUI extends StatelessWidget {
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final VoidCallback? onClose;

  const PopUpConfirmationUI({
    Key? key,
    this.onConfirm,
    this.onCancel,
    this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ambil data dari GlobalVar
    final title = GlobalVar.confirmationTitle ?? "Konfirmasi";
    final message = GlobalVar.confirmationMessage ?? "Apakah Anda yakin?";
    final status = GlobalVar.confirmationStatus ?? "info";

    // Tentukan warna & ikon berdasarkan status
    Color confirmColor;
    IconData confirmIcon;
    switch (status) {
      case "danger":
        confirmColor = Colors.red;
        confirmIcon = Icons.delete_forever;
        break;
      case "warning":
        confirmColor = Colors.orange;
        confirmIcon = Icons.warning_amber_rounded;
        break;
      default:
        confirmColor = GlobalVar.primaryColor;
        confirmIcon = Icons.help_outline;
    }

    if (!GlobalVar.popUpConfirmationBoxVisible) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        // Background hitam transparan
        Positioned.fill(child: Container(color: Colors.black.withOpacity(0.5))),

        // Popup Card
        Center(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GlobalVar.radiusLarge),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              width: 320,
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: GlobalVar.fontSizeLarge,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Icon Status
                  Icon(confirmIcon, color: confirmColor, size: 90),
                  const SizedBox(height: 16),

                  // Message
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: GlobalVar.fontSizeMedium,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Tombol Aksi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Tombol Batal
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () {
                          if (onCancel != null) onCancel!();
                          GlobalVar.popUpConfirmationBoxVisible = false;
                        },
                        child: const Text(
                          "Batal",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),

                      // Tombol Konfirmasi
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: confirmColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () {
                          if (onConfirm != null) onConfirm!();
                          GlobalVar.popUpConfirmationBoxVisible = false;
                        },
                        child: const Text(
                          "Ya",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PopUpConfirmationLogic extends ChangeNotifier {
  bool visible = false;
  String title = "";
  String message = "";
  String status = "info"; // success, error, warning, info

  VoidCallback? onConfirm;
  VoidCallback? onCancel;

  /// Mapping status ke warna dan ikon
  final Map<String, Map<String, dynamic>> _statusProperties = {
    "success": {"color": Colors.green, "icon": Icons.check_circle},
    "error": {"color": Colors.red, "icon": Icons.error},
    "warning": {"color": Colors.orange, "icon": Icons.warning},
    "info": {"color": Colors.blue, "icon": Icons.info},
  };

  Color get iconColor => _statusProperties[status]?["color"] ?? Colors.blue;
  IconData get iconData => _statusProperties[status]?["icon"] ?? Icons.info;

  /// Show pop-up
  void show({
    required String title,
    required String message,
    String status = "info",
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    this.title = title;
    this.message = message;
    this.status = status;
    this.onConfirm = onConfirm;
    this.onCancel = onCancel;
    visible = true;
    notifyListeners();
  }

  void hide() {
    visible = false;
    notifyListeners();
  }

  void confirm() {
    Logger.debug("PopUpConfirmationLogic", " Confirm ");
    onConfirm?.call();
    hide();
  }

  void cancel() {
    Logger.debug("PopUpConfirmationLogic", " cancel ");
    onCancel?.call();
    hide();
  }
}



/* @hunterkiller 

call exp :  popUpLogic.show(
                  title: "Hapus Data?",
                  message: "Apakah kamu yakin ingin menghapus data ini?",
                  status: "warning",
                  onConfirm: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Data berhasil dihapus")),
                    );
                  },
                  onCancel: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Dibatalkan")),
                    );
                  },
                ); */