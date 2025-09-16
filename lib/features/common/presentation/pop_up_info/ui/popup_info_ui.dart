import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PopupInfoUi extends StatelessWidget {
  const PopupInfoUi({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PopupInfoLogic>(
      builder: (context, logic, _) {
        final model = logic.popupInfo;
        final property = logic.getProperty();

        if (!model.visible) return const SizedBox.shrink();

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
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    width: 300,
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // STATUS
                        Text(
                          model.status?.toUpperCase() ?? "-",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        // ICON
                        Icon(property.icon, color: property.color, size: 100),
                        const SizedBox(height: 16),

                        // TITLE
                        if (model.errorTitle != null &&
                            model.errorTitle!.isNotEmpty)
                          Text(
                            model.errorTitle!,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        const SizedBox(height: 16),

                        // PESAN ERROR
                        Text(
                          model.errorMessage ?? "",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // BUTTON TUTUP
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
                          onPressed: logic.hide,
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
          ),
        );
      },
    );
  }
}
