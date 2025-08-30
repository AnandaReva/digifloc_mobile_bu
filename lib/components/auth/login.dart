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

    /*  return ChangeNotifierProvider(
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
    ); */
    return ChangeNotifierProvider(
      create: (_) => LoginLogic(),
      child: const _LoginContentWrapper(),
    );
  }
}

class _LoginContentWrapper extends StatefulWidget {
  const _LoginContentWrapper({Key? key}) : super(key: key);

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

                          // Tampilkan error jika ada
                          if (widget.logic.usernameError.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, bottom: 4),
                              child: Text(
                                widget.logic.usernameError,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          SizedBox(height: GlobalVar.paddingSmall),
                          TextField(
                            controller: widget.usernameController,
                            onChanged: (value) {
                              widget.logic.usernameRules(value);
                            },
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
                            'Kata Sandi',
                            style: TextStyle(
                              fontSize: GlobalVar.fontSizeRegular,
                              fontWeight: FontWeight.w500,
                              color: GlobalVar.textPrimary,
                            ),
                          ),

                          // Tampilkan error jika ada
                          if (widget.logic.passwordError.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, bottom: 4),
                              child: Text(
                                widget.logic.passwordError,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                          SizedBox(height: GlobalVar.paddingSmall),
                          TextField(
                            controller: widget.passwordController,
                            obscureText: !widget.logic.isPasswordVisible,
                            onChanged: (value) {
                              widget.logic.passwordRules(value);
                            },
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
                                      if (!widget.logic.isLoginButtonEnabled) {
                                        return;
                                      }

                                      await widget.logic.submitLogin(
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
                                    : GlobalVar.primaryColor,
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

  /* ------- validation ----------- */

  String _usernameError = '';
  String _passwordError = '';

  String get usernameError => _usernameError;
  String get passwordError => _passwordError;

  void usernameRules(String usernameInput) {
    _usernameLogin = usernameInput.trim();

    if (_usernameLogin.isEmpty) {
      _usernameError = "Username tidak boleh kosong";
    } else if (_usernameLogin.length < 2) {
      _usernameError = "Username minimal 2 karakter";
    } else {
      _usernameError = '';
    }

    notifyListeners();
  }

  void passwordRules(String passwordInput) {
    if (passwordInput.isEmpty) {
      _passwordError = "Password tidak boleh kosong";
    } else if (passwordInput.length < 8) {
      _passwordError = "Password minimal 8 karakter";
    } else {
      _passwordError = '';
    }

    notifyListeners();
  }

  bool get isLoginButtonEnabled {
    return _usernameLogin.trim().isNotEmpty &&
        _usernameError.isEmpty &&
        _passwordError.isEmpty;
  }

  Future<void> submitLogin(String username, String password) async {
    _usernameLogin = username.trim();
    _setLoading(true);

    if (_usernameLogin.isEmpty || password.isEmpty) {
      _setLoading(false);
      return;
    }

    _halfNonce = Utils.randomString(8);
    Logger.debug("submitLogin", "Generated halfNonce: $_halfNonce");

    bool loginOk = await _login(_usernameLogin, _halfNonce);
    if (!loginOk) {
      Logger.error("submitLogin", "Login failed during _login step");
      _setLoading(false);
      return;
    }

    _challengeResponse = _calculateChallengeResponse(password)!;

    bool verifyOk = await _verifyChallengeResponse(
      _fullNonce,
      _challengeResponse,
    );
    if (!verifyOk) {
      Logger.error(
        "submitLogin",
        "Login failed during _verifyChallengeResponse step",
      );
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

  /* ---------------- LOGIN ---------------- */
  Future<bool> _login(String username, String halfNonce) async {
    try {
      final params = {"username": username, "half_nonce": halfNonce};
      final response = await RequestHelper.authProcess(
        processName: "login",
        params: params,
      );

      Logger.debug("_login", "params: $params");
      Logger.debug("_login", "response: $response");

      final payload = response["payload"];
      final errorCode = response["error_code"]?.toString() ?? "999999";

      if (payload?["status"] != "success") {
        handleProcessResponse(errorCode, "Gagal login");
        return false;
      }

      _salt = payload['salt'];
      _fullNonce = payload['full_nonce'];
      Logger.debug("_login", "Received salt and full_nonce from server");
      return true;
    } catch (e) {
      handleProcessResponse('500', "Gagal login");
      return false;
    }
  }

  /* ------------- VERIFY CHALENGE RESPONSE -------------- */
  Future<bool> _verifyChallengeResponse(
    String fullNonceParam,
    String challengeResponseParam,
  ) async {
    try {
      final params = {
        "full_nonce": fullNonceParam,
        "challenge_response": challengeResponseParam,
      };
      final response = await RequestHelper.authProcess(
        processName: "verify_challenge_response",
        params: params,
      );

      Logger.debug("_verifyChallengeResponse", "params: $params");
      Logger.debug("_verifyChallengeResponse", "response: $response");

      final payload = response["payload"];
      final errorCode = response["error_code"]?.toString() ?? "999999";

      // ✅ Kalau status success, simpan user_data & session
      if (payload?["status"] != "success") {
        handleProcessResponse(errorCode, "Gagal login");

        return false;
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
      handleProcessResponse('500', "Gagal login");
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

  /* ---------------  POP UP INFO BOX --------------------- */

  VoidCallback? _onRefreshUI;

  void setRefreshCallback(VoidCallback callback) {
    _onRefreshUI = callback;
  }

  void handleProcessResponse(String code, String message) {
    String title;
    String defaultMsg;
    String status;

    switch (code) {
      case "000":
        title = "Sukses";
        defaultMsg = "Proses berhasil";
        status = "success";
        break;

      case "401":
        title = "Username atau Pasword Salah";
        defaultMsg = "Gagal terotorisasi";
        status = "error";
        break;

      case "403":
        title = "Akses Ditolak";
        defaultMsg = "Anda tidak memiliki akses";
        status = "error";
        break;

      case "400":
        title = "Bad Request";
        defaultMsg = "Input tidak valid";
        status = "warning";
        break;

      case "500":
        title = "Kesalahan Server";
        defaultMsg = "Terjadi kesalahan pada server";
        status = "error";
        break;

      default:
        title = "Kesalahan Tidak Dikenal";
        defaultMsg = "Terjadi kesalahan tidak dikenal";
        status = "error";
        break;
    }

    // Panggil popup
    _showProcessPopup(title, message.isNotEmpty ? message : defaultMsg, status);
  }

  /// Fungsi untuk memunculkan popup sesuai status
  void _showProcessPopup(String title, String message, String status) {
    Logger.debug(
      "_showProcessPopup",
      "title: $title | message: $message | status: $status",
    );

    // Update GlobalVar untuk PopUpInfoBox
    GlobalVar.status = status; // success / error / warning / info
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message;
    GlobalVar.popUpInfoBoxVisible = true;

    // Rebuild UI agar popup tampil
    if (_onRefreshUI != null) {
      _onRefreshUI!();
    } else {
      // safeNotifyListeners();
    }
  }

  /* --------------- POPUP CONFIRMATION BOX --------------------- */

  void HandleConfirmation({
    required String title,
    required String message,
    required String status,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    Logger.debug(
      "handleConfirmation",
      "title: $title - message: $message - status: $status",
    );

    GlobalVar.confirmationTitle = title;
    GlobalVar.confirmationMessage = message;
    GlobalVar.confirmationStatus = status;
    GlobalVar.onConfirmCallback = onConfirm;
    GlobalVar.onCancelCallback = onCancel;
    GlobalVar.popUpConfirmationBoxVisible = true;

    //  safeNotifyListeners();
  }
}
