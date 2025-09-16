// lib/components/auth/login.dart
import "package:digifloc_mobile_service/core/utils/logger.dart";
import "package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart";
import "package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart";
import "package:digifloc_mobile_service/features/common/presentation/pop_up_info/ui/popup_info_ui.dart";
import "package:digifloc_mobile_service/features/sso/presentation/login/logic/login_logic.dart";
import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";

class LoginUi extends StatelessWidget {
  const LoginUi({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.debug("LoginUi", "📍 LoginUi loaded");

    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginLogic()),
        ChangeNotifierProvider(create: (_) => PopupInfoLogic()),
      ],
      child: const _LoginContentWrapper(),
    );
  }
}

class _LoginContentWrapper extends StatefulWidget {
  const _LoginContentWrapper();

  @override
  State<_LoginContentWrapper> createState() => _LoginContentWrapperState();
}

class _LoginContentWrapperState extends State<_LoginContentWrapper> {
  late final TextEditingController usernameController;
  late final TextEditingController passwordController;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginLogic>(
      builder: (context, logic, child) {
        return _LoginContent(
          logic: logic,
          usernameController: usernameController,
          passwordController: passwordController,
        );
      },
    );
  }
}

class _LoginContent extends StatefulWidget {
  final LoginLogic logic;
  final TextEditingController usernameController;
  final TextEditingController passwordController;

  const _LoginContent({
    required this.logic,
    required this.usernameController,
    required this.passwordController,
  });

  @override
  State<_LoginContent> createState() => _LoginContentState();
}

class _LoginContentState extends State<_LoginContent> {
  @override
  void dispose() {
    // Restore status bar when leaving this screen
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    super.dispose();
  }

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
                  // Top section with background image (50% of screen)
                  Expanded(
                    flex: 5,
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

                  // Bottom section with login form (40% of screen)
                  Expanded(
                    flex: 4,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Back button and title
                            Stack(
                              children: [
                                // Back button positioned on the left
                                Positioned(
                                  left: 0,
                                  child: GestureDetector(
                                    onTap: () {
                                      widget.logic.toOnBoarding(context);
                                    },
                                    child: Icon(
                                      Icons.arrow_back_ios,
                                      size: AppTheme.fontSizeLarge,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                // Centered title
                                Center(
                                  child: Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: AppTheme.fontSizeLarge,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: AppTheme.paddingLarge),

                            // Username field
                            Text(
                              'Nama Pengguna',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeRegular,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),

                            // Tampilkan error jika ada
                            if (widget.logic.usernameError.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 4,
                                ),
                                child: Text(
                                  widget.logic.usernameError,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            SizedBox(height: AppTheme.paddingSmall),
                            TextField(
                              controller: widget.usernameController,
                              onChanged: (value) {
                                widget.logic.usernameRules(value);
                              },
                              decoration: InputDecoration(
                                hintText: 'Masukkan nama pengguna',
                                hintStyle: TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                                suffixIcon: Icon(
                                  Icons.person_outline,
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
                              style: const TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: AppTheme.paddingLarge),

                            // Password field
                            Text(
                              'Kata Sandi',
                              style: TextStyle(
                                fontSize: AppTheme.fontSizeRegular,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),

                            // Tampilkan error jika ada
                            if (widget.logic.passwordError.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 4,
                                ),
                                child: Text(
                                  widget.logic.passwordError,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                            SizedBox(height: AppTheme.paddingSmall),
                            TextField(
                              controller: widget.passwordController,
                              obscureText: !widget.logic.isPasswordVisible,
                              onChanged: (value) {
                                widget.logic.passwordRules(value);
                              },
                              decoration: InputDecoration(
                                hintText: '• • • • • • • •',
                                hintStyle: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: AppTheme.fontSizeMedium,
                                ),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    widget.logic.togglePasswordVisibility();
                                  },
                                  child: Icon(
                                    widget.logic.isPasswordVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: AppTheme.textSecondary,
                                  ),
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

                            SizedBox(height: AppTheme.paddingXL),

                            // Login button
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed:
                                    (widget.logic.isLoading ||
                                        !widget.logic.isLoginButtonEnabled)
                                    ? null
                                    : () async {
                                        final username =
                                            widget.usernameController.text;
                                        final password =
                                            widget.passwordController.text;

                                        widget.logic.usernameRules(username);
                                        widget.logic.passwordRules(password);

                                        // Jika masih ada error, hentikan
                                        if (!widget
                                            .logic
                                            .isLoginButtonEnabled) {
                                          return;
                                        }

                                        await widget.logic.submitLogin(
                                          context,
                                          username,
                                          password,
                                        );
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      (widget.logic.isLoading ||
                                          !widget.logic.isLoginButtonEnabled)
                                      ? Colors
                                            .grey // Warna tombol saat disable
                                      : AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.paddingXL,
                                    ),
                                  ),
                                ),
                                child: widget.logic.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                    : Text(
                                        'Login',
                                        style: TextStyle(
                                          fontSize: AppTheme.fontSizeMedium,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),

                            SizedBox(height: AppTheme.paddingLarge),

                            // Forgot password link
                            Center(
                              child: GestureDetector(
                                onTap: () {
                                  widget.logic.toResetPassword(context);
                                },
                                child: Text(
                                  'Lupa password?',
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
