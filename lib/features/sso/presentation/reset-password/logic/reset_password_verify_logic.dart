import 'package:digifloc_mobile_service/core/api/sso/api_sso_service.dart';
import 'package:digifloc_mobile_service/core/crypto/crypto.dart';
import 'package:digifloc_mobile_service/core/repository/sso/reset_password_repository.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/sso/model/reset_password_model.dart';
import 'package:flutter/material.dart';

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:provider/provider.dart';

class ResetPasswordVerifyLogic extends ChangeNotifier {
  final className = "[ResetPasswordVerifyLogic]";

  final ResetPasswordModel _model = ResetPasswordModel();

  final String token;

  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _newPasswordError = '';
  String _confirmPasswordError = '';

  BuildContext? _currentContext;
  final PopupInfoLogic popupInfoLogic;
  final PopupConfirmLogic popupConfirmLogic;

  // ================= Dependencies =================

  final Function() onNavigateToLogin;

  // ================= Constructor =================
  ResetPasswordVerifyLogic(
    this.popupInfoLogic,
    this.popupConfirmLogic, {
    required this.token,
    required this.onNavigateToLogin,
  });

  // ================= Getters =================
  bool get isNewPasswordVisible => _isNewPasswordVisible;
  bool get isConfirmPasswordVisible => _isConfirmPasswordVisible;
  String get newPasswordError => _newPasswordError;
  String get confirmPasswordError => _confirmPasswordError;

  bool get isResetButtonEnabled {
    return _model.resetToken != null &&
        _model.resetToken!.isNotEmpty &&
        _newPasswordError.isEmpty &&
        _confirmPasswordError.isEmpty &&
        newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty;
  }

  // ================= UI Logic =================

  bool _isInitialized = false;

  void init(BuildContext context) async {
    _currentContext = context;
    if (_isInitialized) {
      Logger.info("$className - init", "Sudah diinisialisasi, skip");
      return;
    }

    _isInitialized = true;

    _model.resetToken = token;
    notifyListeners();

    // ================= Cek validitas token =================
    bool valid = await isTokenValid(token);
    if (!valid) {
      Logger.warning("$className - init", "Token expired atau tidak valid");

      // Tampilkan popup
      showPopup(
        status: "error",
        title: "Token Tidak Valid",
        message: "Token reset password tidak valid atau sudah kedaluwarsa",
        caller: "init",
      );

      // Delay sejenak supaya popup tampil sebelum redirect
      Future.delayed(const Duration(seconds: 2), () {
        onNavigateToLogin(); // redirect ke login
      });
    }
  }

  void newPasswordRules(String passwordInput) {
    if (passwordInput.isEmpty) {
      _newPasswordError = "Password tidak boleh kosong";
    } else if (passwordInput.length < 8) {
      _newPasswordError = "Password minimal 8 karakter";
    } else {
      _newPasswordError = '';
    }
    notifyListeners();
  }

  void confirmPasswordRules(String passwordInput, String newPassword) {
    if (passwordInput.isEmpty) {
      _confirmPasswordError = "Konfirmasi password tidak boleh kosong";
    } else if (passwordInput != newPassword) {
      _confirmPasswordError = "Password tidak cocok";
    } else {
      _confirmPasswordError = '';
    }
    notifyListeners();
  }

  void toggleNewPasswordVisibility() {
    _isNewPasswordVisible = !_isNewPasswordVisible;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
    notifyListeners();
  }

  // ================= Helper Methods =================
  void showPopup({
    required String status,
    required String title,
    required String message,
    String caller = "unknown",
  }) {
    Logger.info(
      "$className - showPopup",
      "Memanggil showPopup dari caller: $caller",
    );
    Logger.debug(
      "$className - showPopup",
      "Status: $status, Title: $title, Message: $message",
    );

    if (_currentContext != null) {
      Logger.info(
        "$className - showPopup",
        "Context tersedia, menampilkan popup",
      );
      _currentContext!.read<PopupInfoLogic>().show(
        status: status,
        title: title,
        message: message,
      );
      Logger.info("$className - showPopup", "Popup berhasil ditampilkan");
    } else {
      Logger.warning(
        "$className - showPopup",
        "Context tidak tersedia, popup tidak dapat ditampilkan",
      );
    }
  }

  void showConfirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    required String confirmText,
    VoidCallback? onCancel,
  }) {
    Logger.info("$className - showConfirm", "Memanggil showConfirm");
    Logger.debug(
      "$className - showConfirm",
      "Title: $title, Message: $message, ConfirmText: $confirmText",
    );

    if (_currentContext != null) {
      Logger.info(
        "$className - showConfirm",
        "Context tersedia, menampilkan popup konfirmasi",
      );
      _currentContext!.read<PopupConfirmLogic>().show(
        title: title,
        message: message,
        onConfirm: onConfirm,
        confirmText: confirmText,
        onCancel: onCancel,
      );
      Logger.info(
        "$className - showConfirm",
        "Popup konfirmasi berhasil ditampilkan",
      );
    } else {
      Logger.warning(
        "$className - showConfirm",
        "Context tidak tersedia, popup konfirmasi tidak dapat ditampilkan",
      );
    }
  }

  // === LOADING SPINNER ===
  void showLoading() {
    Logger.info("$className - showLoading", "Menampilkan loading spinner");
    LoadingSpinnerLogic.show();
    Logger.info("$className - showLoading", "Loading spinner ditampilkan");
  }

  void hideLoading() {
    Logger.info("$className - hideLoading", "Menyembunyikan loading spinner");
    LoadingSpinnerLogic.hide();
    Logger.info("$className - hideLoading", "Loading spinner disembunyikan");
  }

  // ================= Business Logic =================

  //validate token

  Future<bool> isTokenValid(String encryptedToken) async {
    try {
      final String? appKey = Utils.getEnv("APP_KEY");
      if (appKey == null || appKey.isEmpty) {
        Logger.debug("$className - isTokenValid", "APP_KEY is null or empty");
        return false;
      }

      // appKey dijamin non-nullable sekarang
      final decryptedToken = Crypto.decryptAES256(encryptedToken, appKey);
      Logger.debug(
        "$className - isTokenValid",
        "Decrypted token: $decryptedToken",
      );

      final parts = decryptedToken?.split('|');
      Logger.debug("$className - isTokenValid", "Token parts: $parts");
      if (parts == null || parts.length < 2) {
        Logger.debug("$className - isTokenValid", "Invalid token format");
        return false;
      }

      final expireTimestamp = int.tryParse(parts.last) ?? 0;
      Logger.debug(
        "$className - isTokenValid",
        "Token expire timestamp: $expireTimestamp (${Utils.epochToDate(expireTimestamp)})",
      );

      final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      final nowDateTime = Utils.epochToDate(now);
      Logger.debug(
        "$className - isTokenValid",
        "Current timestamp: $now ($nowDateTime)",
      );

      // Hitung selisih waktu
      final timeDifference = expireTimestamp - now;
      final timeDifferenceAbs = timeDifference.abs();
      final timeDirection = timeDifference >= 0
          ? "belum kedaluwarsa"
          : "sudah kedaluwarsa";

      Logger.debug(
        "$className - isTokenValid",
        "Selisih waktu: $timeDifferenceAbs detik ($timeDirection)",
      );

      final isValid = now <= expireTimestamp;
      Logger.debug("$className - isTokenValid", "Token validity: $isValid");

      return isValid;
    } catch (e, stackTrace) {
      Logger.error(
        "$className - isTokenValid",
        "Token decrypt error: $e\nStack: $stackTrace",
      );
      return false;
    }
  }

  Future<void> submitNewPassword({
    required String newPassword,
    required String confirmPassword,
    VoidCallback? onSuccess,
  }) async {
    if (token.isEmpty) {
      showPopup(
        status: "error",
        title: "Gagal Reset Password",
        message: "Token tidak valid",
        caller: "submitNewPassword",
      );

      return;
    }

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      showPopup(
        status: "error",
        title: "Gagal Reset Password",
        message: "Password harus diisi",
        caller: "submitNewPassword",
      );

      return;
    }

    if (newPassword != confirmPassword) {
      showPopup(
        status: "error",
        title: "Gagal Reset Password",
        message: "Password tidak cocok",
        caller: "submitNewPassword",
      );

      return;
    }

    showLoading();

    try {
      final response = await doSubmitNewPassword(token, newPassword);
      final errorCode = response['error_code'];
      final payload = response['payload'] ?? {};

      if (errorCode != "000") {
        String message = "Terjadi kesalahan (kode: $errorCode)";
        if (errorCode == "401") {
          message = "Token tidak valid atau sudah kedaluwarsa";
        } else if (errorCode == "403") {
          message = "Password tidak memenuhi aturan";
        }
        showPopup(
          status: "error",
          title: "Gagal Reset Password",
          message: message,
          caller: "submitNewPassword",
        );
        return;
      }

      // ✅ Success

      showPopup(
        status: "success",
        title: "Sukses Reset Password",
        message: "Password berhasil diubah, silahkan login kembali",
        caller: "submitNewPassword",
      );

      // Navigasi ke login & hapus deep link
      Future.delayed(const Duration(seconds: 3), () {
    
        onNavigateToLogin();
      });


    } catch (e) {
      Logger.error("$className - submitNewPassword", "Exception: $e");
    } finally {
      hideLoading();
    }
  }

  Future<Map<String, dynamic>> doSubmitNewPassword(
    String token,
    String password,
  ) async {
    final api = ApiSsoService();
    final repo = ResetPasswordRepository(api);

    final response = await repo.verifyResetPassword(token, password);

    return {
      "error_code": response['error_code']?.toString(),
      "payload": response['payload'] is Map
          ? Map<String, dynamic>.from(response['payload'])
          : {},
      "raw_response": response,
    };
  }

  // ================= Controllers =================
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
