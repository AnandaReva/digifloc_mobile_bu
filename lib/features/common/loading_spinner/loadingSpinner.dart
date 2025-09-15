import 'package:digifloc_mobile_service/features/common/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:flutter/material.dart';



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
