import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ================= LOGIC =================
class LoadingSpinnerLogic extends ChangeNotifier {
  // --- Singleton instance ---
  static final LoadingSpinnerLogic _instance = LoadingSpinnerLogic._internal();
  LoadingSpinnerLogic._internal();

  static LoadingSpinnerLogic get instance => _instance;

  // --- State ---
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- Static API ---
  static void show() {
    _instance._isLoading = true;
    _instance.notifyListeners();
  }

  static void hide() {
    _instance._isLoading = false;
    _instance.notifyListeners();
  }
}

class LoadingSpinnerUI extends StatelessWidget {
  final Widget child;
  const LoadingSpinnerUI({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LoadingSpinnerLogic.instance,
      builder: (context, _) {
        return Stack(
          children: [
            child,
            if (LoadingSpinnerLogic.instance.isLoading)
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: true,
                  child: Container(
                    color: Colors.black.withOpacity(0.4), // 👈 semi transparan
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
