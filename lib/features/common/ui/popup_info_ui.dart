//lib/features/common/presentation/ui/popup_info_ui.dart

import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/features/common/model/popup_info.dart';
import 'package:digifloc_mobile_service/features/common/logic/popup_info_logic.dart';

class PopupInfoUi extends StatelessWidget {
  final PopupInfo popupInfo;
  final VoidCallback onClose;

  const PopupInfoUi({
    super.key,
    required this.popupInfo,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    if (!popupInfo.visible) return const SizedBox.shrink();

    final logic = PopupInfoLogic(popupInfo);
    final property = logic.getProperty();

    return Stack(
      children: [
        Positioned.fill(child: Container(color: Colors.black.withOpacity(0.5))),
        Center(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              width: 300,
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ===================== STATUS =====================
                  Text(
                    popupInfo.status?.toUpperCase() ?? "-",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // ===================== ICON =====================
                  Icon(property.icon, color: property.color, size: 100),
                  const SizedBox(height: 16),

                  // ===================== TITLE =====================
                  if (popupInfo.errorTitle != null &&
                      popupInfo.errorTitle!.isNotEmpty)
                    Text(
                      popupInfo.errorTitle!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 16),

                  // ===================== PESAN ERROR =====================
                  Text(
                    popupInfo.errorMessage ?? "",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // ===================== BUTTON TUTUP =====================
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: property.color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onPressed: onClose,
                    child: const Text(
                      "Tutup",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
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


/* @hunterKiller
  call exp : PopupInfoUi(
  popupInfo: const PopupInfo(
    visible: true,
    status: "error",
    errorMessage: "Terjadi kesalahan koneksi",
    errorTitle: "Koneksi Gagal",
  ),
  onClose: () {
    print("Popup ditutup");
  },
);

 */