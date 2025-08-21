import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:flutter/material.dart';

class PopUpConfirmationUI extends StatefulWidget {
  final PopUpConfirmationLogic logic;

  const PopUpConfirmationUI({super.key, required this.logic});

  @override
  State<PopUpConfirmationUI> createState() => _PopUpConfirmationUIState();
}

class _PopUpConfirmationUIState extends State<PopUpConfirmationUI> {
  @override
  void initState() {
    super.initState();
    widget.logic.addListener(_onLogicUpdate);
  }

  @override
  void dispose() {
    widget.logic.removeListener(_onLogicUpdate);
    super.dispose();
  }

  void _onLogicUpdate() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final logic = widget.logic;

    if (!logic.visible) return const SizedBox.shrink();

    return Stack(
      children: [
        /// Background Overlay
        Positioned.fill(
          child: GestureDetector(
            onTap: logic.hide,
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),
        ),

        /// Popup Card
        Center(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// Title
                  Text(
                    logic.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  /// Icon Status
                  Icon(logic.iconData, color: logic.iconColor, size: 80),
                  const SizedBox(height: 16),

                  /// Message
                  Text(
                    logic.message,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  /// Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: logic.confirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(100, 45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text("Ya"),
                      ),
                      ElevatedButton(
                        onPressed: logic.cancel,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(100, 45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text("Batal"),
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

  //Logger.debug("PopUpConfirmationLogic", "_statusProperties : $statusProperties");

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

  /// Hide pop-up
  void hide() {
    visible = false;
    notifyListeners();
  }

  /// Klik tombol "Ya"
  void confirm() {
    onConfirm?.call();
    hide();
  }

  /// Klik tombol "Batal"
  void cancel() {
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