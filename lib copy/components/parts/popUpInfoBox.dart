import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:digifloc_mobile_service/globalVar.dart';

// ===================== UI Wrapper =====================
class PopUpInfoBoxUI extends StatelessWidget {
  final VoidCallback onClose;

  const PopUpInfoBoxUI({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return const PupUpInfoBoxUIContent();
  }
}

// ===================== UI Content =====================
class PupUpInfoBoxUIContent extends StatefulWidget {
  const PupUpInfoBoxUIContent({super.key});

  @override
  State<PupUpInfoBoxUIContent> createState() => _PupUpInfoBoxUIContentState();
}

class _PupUpInfoBoxUIContentState extends State<PupUpInfoBoxUIContent> {
  late final PopUpInfoBoxLogic logic;

  @override
  void initState() {
    super.initState();
    logic = PopUpInfoBoxLogic();
  }

  @override
  Widget build(BuildContext context) {
    if (!GlobalVar.popUpInfoBoxVisible) return const SizedBox.shrink();

    final property = logic.getProperty();

    return Stack(
      children: [
        Positioned.fill(child: Container(color: Colors.black.withOpacity(0.5))),
        Center(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GlobalVar.radiusLarge),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              width: 300,
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ===================== STATUS (PALING ATAS) =====================
                  Text(
                    GlobalVar.status?.toUpperCase() ?? "-",
                    style: const TextStyle(
                      fontSize: GlobalVar.fontSizeLarge,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                 

                  // ===================== ICON =====================
                  Icon(property.icon, color: property.color, size: 100),
                  const SizedBox(height: 16),

                   // ===================== TITLE  =====================
                  if (GlobalVar.errorTitle != null &&
                      GlobalVar.errorTitle!.isNotEmpty)
                    Text(
                      GlobalVar.errorTitle!,
                      style: const TextStyle(
                        fontSize: GlobalVar.fontSizeLarge,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 16),

                  // ===================== PESAN ERROR =====================
                  Text(
                    GlobalVar.errorMessage ?? "",
                    style: const TextStyle(
                      fontSize: GlobalVar.fontSizeMedium,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // ===================== BUTTON TUTUP =====================
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GlobalVar.primaryColor,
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
                      GlobalVar.popUpInfoBoxVisible = false;
                      setState(() {}); // refresh biar pop-up tertutup
                    },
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

// ===================== Logic =====================
class PopUpInfoBoxLogic {
  _Property getProperty() {
    Logger.debug(
      'PopUpInfoBoxLogic - '
      'status=${GlobalVar.status}, '
      'message=${GlobalVar.errorMessage}, '
      'title=${GlobalVar.errorTitle}, '
      'visible=${GlobalVar.popUpInfoBoxVisible}',
    );

    switch (GlobalVar.status) {
      case "success":
        return _Property(
          color: GlobalVar.primaryColor,
          icon: Icons.check_circle,
        );
      case "error":
        return _Property(color: GlobalVar.dangerColor, icon: Icons.error);
      case "info":
        return _Property(color: GlobalVar.secondaryColor, icon: Icons.info);
      case "warning":
        return _Property(color: GlobalVar.warningColor, icon: Icons.warning);
      default:
        return _Property(
          color: GlobalVar.nonActiveColor,
          icon: Icons.help_outline,
        );
    }
  }
}

class _Property {
  final Color color;
  final IconData icon;
  _Property({required this.color, required this.icon});
}


/* @hunterkiller
  call exp :
  PopUpInfoBoxUI(
      status: "error",
      errorMessage: "Terjadi kesalahan koneksi",
      errorTitle: "Koneksi Gagal",
      popUpInfoBoxVisible: true,
      onClose: () {
        print("Popup ditutup");
      },
  )
*/


/* @hunterkiller
  call exp :
  PopUpInfoBoxUI(
      status: "error",
      errorMessage: "Terjadi kesalahan koneksi",
      errorTitle: "KOneksi Gagal",
      popUpInfoBoxVisible: true,
      onClose: () {
        print("Popup ditutup");
      },
  )


 */