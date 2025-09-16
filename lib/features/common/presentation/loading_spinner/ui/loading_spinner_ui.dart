import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:flutter/material.dart';



class LoadingSpinnerUi extends StatelessWidget {
  final Widget child;
  const LoadingSpinnerUi({super.key, required this.child});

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
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.1), 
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
