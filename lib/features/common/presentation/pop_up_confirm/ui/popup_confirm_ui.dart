
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/model/popup_confirm_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PopupConfirmUi extends StatelessWidget {
  const PopupConfirmUi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PopupConfirmLogic>(
      builder: (context, logic, _) {
        final PopupConfirmModel popup = logic.popup;

        if (!popup.visible) return const SizedBox.shrink();

        // Tentukan warna & ikon berdasarkan status
        Color confirmColor;
        IconData confirmIcon;
        switch (popup.status) {
          case "success":
            confirmColor = Colors.green;
            confirmIcon = Icons.check_circle;
            break;
          case "error":
            confirmColor = Colors.red;
            confirmIcon = Icons.error;
            break;
          case "warning":
            confirmColor = Colors.orange;
            confirmIcon = Icons.warning_amber_rounded;
            break;
          default:
            confirmColor = Colors.blue;
            confirmIcon = Icons.info;
        }

        return Material( // ✅ tambahkan Material
          color: Colors.transparent,
          child: Stack(
            children: [
              // Background hitam transparan
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.5)),
              ),

              // Popup Card
              Center(
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
                          popup.title ?? "Konfirmasi",
                          style: const TextStyle(
                            fontSize: 20,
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
                          popup.message ?? "Apakah Anda yakin?",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Tombol Aksi
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Batal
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
                              onPressed: () => logic.cancel(),
                              child: const Text(
                                "Batal",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),

                            // Konfirmasi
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
                              onPressed: () => logic.confirm(),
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
          ),
        );
      },
    );
  }
}


/*  context.read<PopUpConfirmationLogic>().show(
            title: "Peringatan Sensor",
            message: "Nilai sensor terlalu tinggi!",
            status: "warning",
            onConfirm: () {
              // aksi saat user menekan "Ya"
              print("User konfirmasi warning sensor");
            },
            onCancel: () {
              // aksi saat user menekan "Batal"
              print("User batal");
            },
          );
     */