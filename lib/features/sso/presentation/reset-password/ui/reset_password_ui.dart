// lib/features/sso/presentation/reset-password/ui/reset_password_ui.dart
import "package:digifloc_mobile_service/core/config/app_theme.dart";
import "package:digifloc_mobile_service/core/utils/logger.dart";
import "package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart";
import "package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart";
import "package:digifloc_mobile_service/features/common/presentation/pop_up_info/ui/popup_info_ui.dart";
import "package:digifloc_mobile_service/features/sso/presentation/reset-password/logic/reset_password_logic.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:go_router/go_router.dart";
import "package:provider/provider.dart";

class ResetPasswordUi extends StatelessWidget {
  const ResetPasswordUi({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.debug("ResetPasswordUi", "📍 ResetPasswordUi loaded");

    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    return ChangeNotifierProvider(
      create: (context) => ResetPasswordLogic(
        popupInfoLogic: context.read<PopupInfoLogic>(), 
        onNavigateToLogin: () => context.go('/login'),
      ),
      child: const _ResetPasswordContentWrapper(),
    );
  }
}



class _ResetPasswordContentWrapper extends StatefulWidget {
  const _ResetPasswordContentWrapper();

  @override
  State<_ResetPasswordContentWrapper> createState() =>
      _ResetPasswordContentWrapperState();
}

class _ResetPasswordContentWrapperState
    extends State<_ResetPasswordContentWrapper> {
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    // Restore status bar
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ResetPasswordLogic>(
      builder: (context, logic, _) {
        return _ResetPasswordContent(
          logic: logic,
          emailController: emailController,
        );
      },
    );
  }
}

class _ResetPasswordContent extends StatelessWidget {
  final ResetPasswordLogic logic;
  final TextEditingController emailController;

  const _ResetPasswordContent({
    required this.logic,
    required this.emailController,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        LoadingSpinnerUi(
          child: Scaffold(
            body: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Column(
                children: [
                  // Top background image
                  Expanded(
                    flex: 6,
                    child: SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        'assets/background-image.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                size: 80,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Bottom form
                  Expanded(
                    flex: 4,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Back button + Title
                            Stack(
                              children: [
                                Positioned(
                                  left: 0,
                                  child: GestureDetector(
                                    onTap: () => logic.toLoginPage(),
                                    child: Icon(
                                      Icons.arrow_back_ios,
                                      size: AppTheme.fontSizeLarge,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    'Reset Password',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeLarge,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: AppTheme.paddingXL),

                            Text(
                              'Masukkan email Anda untuk menerima link reset password',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeRegular,
                                color: AppTheme.textSecondary,
                                height: 1.4,
                              ),
                            ),

                            SizedBox(height: AppTheme.paddingXL),

                            // Label email
                            Text(
                              'Email',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeRegular,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: AppTheme.paddingSmall),
                            // SizedBox(height: 8),


                            // Input email
                            TextField(
                              controller: emailController,
                              onChanged: logic.emailRules,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: 'Masukkan email Anda',
                                hintStyle:
                                    TextStyle(color: AppTheme.textSecondary),
                                suffixIcon: Icon(
                                  Icons.email_outlined,
                                  color: AppTheme.textSecondary,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE0E0E0),
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE0E0E0),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppTheme.primaryColor,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeRegular,
                              ),
                            ),

                            if (logic.emailError.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  logic.emailError,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                            SizedBox(height: AppTheme.paddingXL),

                            // Tombol Kirim Link Reset
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: (logic.isLoading ||
                                        logic.emailError.isNotEmpty)
                                    ? null
                                    : () async {
                                        await logic.submitResetRequest(
                                          emailController.text.trim(),
                                        );
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: (logic.isLoading ||
                                          logic.emailError.isNotEmpty)
                                      ? Colors.grey
                                      : AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.paddingXL,
                                    ),
                                  ),
                                ),
                                child: logic.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        'Kirim Link Reset',
                                        style: TextStyle(
                                          fontSize: AppTheme.fontSizeMedium,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),

                            SizedBox(height: AppTheme.paddingLarge),

                            Center(
                              child: GestureDetector(
                                onTap: () => logic.toLoginPage(),
                                child: Text(
                                  'Kembali ke Login',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeRegular,
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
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
            ),
          ),
        ),
        Consumer<PopupInfoLogic>(
          builder: (context, popup, _) {
            return PopupInfoUi();
          },
        ),
      ],
    );
  }
}