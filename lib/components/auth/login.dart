// lib/components/auth/login.dart

import "package:digifloc_mobile_service/components/parts/popUpInfoBox.dart";
import "package:digifloc_mobile_service/crypto/crypto.dart";
import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";

import "package:digifloc_mobile_service/startup/startup.dart";
import "package:digifloc_mobile_service/utils/requestHelper.dart";
import "package:digifloc_mobile_service/utils/sharedfPreference.dart";
import "package:digifloc_mobile_service/utils/utils.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";
class LoginScreenUI extends StatelessWidget {
  const LoginScreenUI({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.debug("LoginScreenUI", "📍 LoginScreenUI loaded");

    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    return ChangeNotifierProvider(
      create: (_) => LoginLogic(),
      child: Consumer<LoginLogic>(
        builder: (context, logic, child) {
          final usernameController = TextEditingController();
          final passwordController = TextEditingController();

          return _LoginContent(
            logic: logic,
            usernameController: usernameController,
            passwordController: passwordController,
          );
        },
      ),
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
    widget.usernameController.dispose();
    widget.passwordController.dispose();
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
        Scaffold(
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
                                    if (GlobalVar.router != null) {
                                      GlobalVar.router!.go('/welcome');
                                    }
                                  },
                                  child: Icon(
                                    Icons.arrow_back_ios,
                                    size: GlobalVar.fontSizeLarge,
                                    color: GlobalVar.textPrimary,
                                  ),
                                ),
                              ),
                              // Centered title
                              Center(
                                child: Text(
                                  'Login',
                                  style: TextStyle(
                                    fontSize: GlobalVar.fontSizeLarge,
                                    fontWeight: FontWeight.w600,
                                    color: GlobalVar.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: GlobalVar.paddingLarge),

                          // Username field
                          Text(
                            'Nama Pengguna',
                            style: TextStyle(
                              fontSize: GlobalVar.fontSizeRegular,
                              fontWeight: FontWeight.w500,
                              color: GlobalVar.textPrimary,
                            ),
                          ),
                          SizedBox(height: GlobalVar.paddingSmall),
                          TextField(
                            controller: widget.usernameController,
                            decoration: InputDecoration(
                              hintText: 'Masukkan nama pengguna',
                              hintStyle: TextStyle(
                                color: GlobalVar.textSecondary,
                              ),
                              suffixIcon: Icon(
                                Icons.person_outline,
                                color: GlobalVar.textSecondary,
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
                                  color: GlobalVar.primaryColor,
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

                          SizedBox(height: GlobalVar.paddingLarge),

                          // Password field
                          Text(
                            'Kata sandi',
                            style: TextStyle(
                              fontSize: GlobalVar.fontSizeRegular,
                              fontWeight: FontWeight.w500,
                              color: GlobalVar.textPrimary,
                            ),
                          ),
                          SizedBox(height: GlobalVar.paddingSmall),
                          TextField(
                            controller: widget.passwordController,
                            obscureText: !widget.logic.isPasswordVisible,
                            decoration: InputDecoration(
                              hintText: '• • • • • • • •',
                              hintStyle: TextStyle(
                                color: GlobalVar.textSecondary,
                                fontSize: GlobalVar.fontSizeMedium,
                              ),
                              suffixIcon: GestureDetector(
                                onTap: () {
                                  widget.logic.togglePasswordVisibility();
                                },
                                child: Icon(
                                  widget.logic.isPasswordVisible
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: GlobalVar.textSecondary,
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
                                  color: GlobalVar.primaryColor,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            style: TextStyle(
                              fontSize: GlobalVar.fontSizeRegular,
                            ),
                          ),

                          SizedBox(height: GlobalVar.paddingXL),

                          // Login button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: widget.logic.isLoading
                                  ? null
                                  : () async {
                                      final username =
                                          widget.usernameController.text;
                                      final password =
                                          widget.passwordController.text;

                                      if (username.isEmpty ||
                                          password.isEmpty) {
                                        return;
                                      }

                                      await widget.logic.submitLogin(
                                        username,
                                        password,
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: GlobalVar.primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    GlobalVar.paddingXL,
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
                                        fontSize: GlobalVar.fontSizeMedium,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),

                          SizedBox(height: GlobalVar.paddingLarge),

                          // Forgot password link
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                widget.logic.toResetPasswordPage();
                              },
                              child: Text(
                                'Lupa password?',
                                style: TextStyle(
                                  fontSize: GlobalVar.fontSizeRegular,
                                  color: GlobalVar.primaryColor,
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

        if (GlobalVar.popUpInfoBoxVisible)
          PopUpInfoBoxUI(
            onClose: () {
              widget.logic.closePopup();
            },
          ),
      ],
    );
  }
}

class LoginLogic with ChangeNotifier {
  // ========================== State ==========================
  String _usernameLogin = "";
  String _halfNonce = "";
  String _fullNonce = "";
  String _challengeResponse = "";
  String _salt = "";
  Map<String, dynamic> _userData = {};
  String _sessionId = "";
  String _sessionSecret = "";
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  // ===================== Getters ====================
  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;

  // ===================== Public Methods ====================
  Future<void> submitLogin(String username, String password) async {
    _usernameLogin = username.trim();
    _setLoading(true);

    if (_usernameLogin.isEmpty || password.isEmpty) {
      _showErrorPopup(
        "Gagal Login",
        "Username atau password tidak boleh kosong",
      );
      _setLoading(false);
      return;
    }

    _halfNonce = Utils.randomString(8);
    Logger.debug("submitLogin", "Generated halfNonce: $_halfNonce");

    bool loginOk = await _login(_usernameLogin, _halfNonce);
    if (!loginOk) {
      _showErrorPopup("Gagal Login", "Gagal memulai proses login");
      _setLoading(false);
      return;
    }

    _challengeResponse = _calculateChallengeResponse(password)!;

    bool verifyOk = await _verifyChallengeResponse(
      _fullNonce,
      _challengeResponse,
    );
    if (!verifyOk) {
      _showErrorPopup("Gagal Login", "Verifikasi login gagal");
      _setLoading(false);
      return;
    }

    Logger.info("submitLogin", "Login successful");
    _setLoading(false);

    final router = GlobalVar.router;
    if (router != null) {
      router.go("/pond-list-page");
    }
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void toResetPasswordPage() {
    Logger.debug("LoginLogic", "Navigating to Reset Password screen");
    GlobalVar.router?.go("/reset-password");
  }

  void closePopup() {
    GlobalVar.popUpInfoBoxVisible = false;
    notifyListeners();
  }

  // ===================== Private Methods =======================
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<bool> _login(String username, String halfNonce) async {
    try {
      final response = await RequestHelper.authProcess(
        processName: "login",
        params: {"username": username, "half_nonce": halfNonce},
      );

      final status = response["status"] ?? "error";
      final errorCode = response["error_code"] ?? "999999";
      final payload = response["payload"];

      if (status != "success") {
        throw Exception(errorCode);
      }

      _salt = payload['salt'];
      _fullNonce = payload['full_nonce'];
      Logger.debug("_login", "Received salt and full_nonce from server");

      return true;
    } catch (e) {
      _handleLoginError(e);
      return false;
    }
  }

  Future<bool> _verifyChallengeResponse(
    String fullNonceParam,
    String challengeResponseParam,
  ) async {
    try {
      final response = await RequestHelper.authProcess(
        processName: "verify_challenge_response",
        params: {
          "full_nonce": fullNonceParam,
          "challenge_response": challengeResponseParam,
        },
      );

      final status = response["status"] ?? "error";
      final errorCode = response["error_code"] ?? "999999";
      final payload = response["payload"];

      if (status != "success") {
        throw Exception(errorCode);
      }

      _userData = payload['user_data'];
      _sessionId = payload['session_id'];
      _sessionSecret = payload['session_secret'];

      await SharedPreference.setLocalStorage("user_data", _userData);
      await SharedPreference.setLocalStorage("session_id", _sessionId);
      await SharedPreference.setLocalStorage("session_secret", _sessionSecret);

      bool isFcmTokenOk = await StartUp.checkFCMToken();
      if (!isFcmTokenOk) {
        Logger.error("StartUp", "❌ FCM token invalid. Forcing re-login...");
        await SharedPreference.clearLocalStorageAll();
        return false;
      }

      return true;
    } catch (e) {
      _handleVerifyError(e);
      return false;
    }
  }

  String? _calculateChallengeResponse(String password) {
    final saltedPassword = Crypto.generateHMAC(password, _salt);
    final response = Crypto.generateHMAC(_fullNonce, saltedPassword);
    Logger.debug(
      "_calculateChallengeResponse",
      "Challenge response calculated",
    );
    return response;
  }

  void _handleLoginError(dynamic e) {
    final errorCode = e.toString().replaceAll("Exception: ", "");
    switch (errorCode) {
      case "401":
        _showErrorPopup("Gagal Login", "Username atau password salah");
        break;
      case "400":
        _showErrorPopup("Gagal Login", "Input tidak valid");
        break;
      case "500":
        _showErrorPopup("Gagal Login", "Terjadi kesalahan server");
        break;
      default:
        _showErrorPopup("Gagal Login", "Terjadi kesalahan tidak dikenal");
        break;
    }
  }

  void _handleVerifyError(dynamic e) {
    final errorCode = e.toString().replaceAll("Exception: ", "");
    switch (errorCode) {
      case "401":
        _showErrorPopup("Gagal Login", "Username atau password salah");
        break;
      case "403":
        _showErrorPopup("Gagal Login", "Akses ditolak");
        break;
      case "400":
        _showErrorPopup("Gagal Login", "Input tidak valid");
        break;
      case "500":
        _showErrorPopup("Gagal Login", "Terjadi kesalahan");
        break;
      default:
        _showErrorPopup("Gagal Login", "Terjadi kesalahan tidak dikenal");
        break;
    }
  }

  void _showErrorPopup(String title, String message) {
    Logger.debug("_showErrorPopup", "title : $title - message: $message");
    GlobalVar.status = "error";
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message;
    GlobalVar.popUpInfoBoxVisible = true;
    notifyListeners();
  }
}
