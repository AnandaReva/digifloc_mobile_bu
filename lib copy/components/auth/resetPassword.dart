import "package:digifloc_mobile_service/utils/requestHelper.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";
import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/components/parts/popUpInfoBox.dart";
import "package:digifloc_mobile_service/business/auth/resetPasswordLogic.dart";

class ResetPasswordScreenUI extends StatelessWidget {
  const ResetPasswordScreenUI({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.debug("ResetPasswordScreenUI", "📍 ResetPasswordScreenUI loaded");

    // Sembunyikan status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    return ChangeNotifierProvider(
      create: (_) => ResetPasswordLogic(),
      child: const _ResetPasswordContentWrapper(),
    );
  }
}

class _ResetPasswordContentWrapper extends StatefulWidget {
  const _ResetPasswordContentWrapper({super.key});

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
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ResetPasswordLogic>(
      builder: (context, logic, child) {
        return Stack(
          children: [
            Scaffold(
              body: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: Column(
                  children: [
                    // Bagian atas dengan background image (60%)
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

                    // Bagian bawah form reset password (40%)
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Back button + Title
                            Stack(
                              children: [
                                Positioned(
                                  left: 0,
                                  child: GestureDetector(
                                    onTap: () {
                                      if (GlobalVar.router != null) {
                                        GlobalVar.router!.go('/login');
                                      }
                                    },
                                    child: Icon(
                                      Icons.arrow_back_ios,
                                      size: GlobalVar.fontSizeLarge,
                                      color: GlobalVar.textPrimary,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    'Reset Password',
                                    style: TextStyle(
                                      fontSize: GlobalVar.fontSizeLarge,
                                      fontWeight: FontWeight.w600,
                                      color: GlobalVar.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: GlobalVar.paddingXL),

                            Text(
                              'Masukkan email Anda untuk menerima link reset password',
                              style: TextStyle(
                                fontSize: GlobalVar.fontSizeRegular,
                                color: GlobalVar.textSecondary,
                                height: 1.4,
                              ),
                            ),

                            SizedBox(height: GlobalVar.paddingXL),

                            // Label email
                            Text(
                              'Email',
                              style: TextStyle(
                                fontSize: GlobalVar.fontSizeRegular,
                                fontWeight: FontWeight.w500,
                                color: GlobalVar.textPrimary,
                              ),
                            ),
                            SizedBox(height: GlobalVar.paddingSmall),

                            // Input email
                            TextField(
                              controller: emailController,
                              onChanged: logic.emailRules,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: 'Masukkan email Anda',
                                hintStyle: TextStyle(
                                  color: GlobalVar.textSecondary,
                                ),
                                suffixIcon: Icon(
                                  Icons.email_outlined,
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
                              style: TextStyle(
                                fontSize: GlobalVar.fontSizeRegular,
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

                            const Spacer(),

                            // Tombol Kirim Link Reset
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: logic.isLoading
                                    ? null
                                    : () async {
                                        await logic.submitResetRequest(
                                          emailController.text.trim(),
                                        );
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: logic.isLoading
                                      ? Colors.grey
                                      : GlobalVar.primaryColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      GlobalVar.paddingXL,
                                    ),
                                  ),
                                ),
                                child: logic.isLoading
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
                                        'Kirim Link Reset',
                                        style: TextStyle(
                                          fontSize: GlobalVar.fontSizeMedium,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),

                            SizedBox(height: GlobalVar.paddingLarge),

                            Center(
                              child: GestureDetector(
                                onTap: () {
                                  if (GlobalVar.router != null) {
                                    GlobalVar.router!.go('/login');
                                  }
                                },
                                child: Text(
                                  'Kembali ke Login',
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
                  ],
                ),
              ),
            ),

            if (GlobalVar.popUpInfoBoxVisible)
              PopUpInfoBoxUI(
                onClose: () {
                  logic.closePopup();
                },
              ),
          ],
        );
      },
    );
  }
}

class ResetPasswordLogic with ChangeNotifier {
  bool _isLoading = false;
  String _emailError = "";

  bool get isLoading => _isLoading;
  String get emailError => _emailError;

  void emailRules(String email) {
    if (email.isEmpty) {
      _emailError = "Email tidak boleh kosong";
    } else if (!email.contains('@') || !email.contains('.')) {
      _emailError = "Format email tidak valid";
    } else {
      _emailError = "";
    }
    notifyListeners();
  }

  Future<void> submitResetRequest(String email) async {
    emailRules(email);
    if (_emailError.isNotEmpty) return;

    _setLoading(true);

    try {
      final params = {"email": email};
      final response = await RequestHelper.authProcess(
        processName: "reset_password",
        params: params,
      );

      Logger.debug("submitResetRequest", "params: $params");
      Logger.debug("submitResetRequest", "response: $response");

      final payload = response["payload"];
      final errorCode = response["error_code"]?.toString() ?? "999999";
      final status =
          response["status"]?.toString() ?? payload?["status"] ?? "error";

      // Jika error 429 (Too Many Requests)
      if (errorCode == "429") {
        final remainingTime = payload?["remaining_time"] ?? 60;
        handleProcesResponse(
          "429",
          "Terlalu banyak percobaan. Coba lagi dalam ${remainingTime} detik",
        );
        return;
      }

      // Jika gagal selain 429
      if (status != "success" || errorCode != "000000") {
        Logger.debug("submitResetRequest", "ErrorCode: $errorCode");
        handleProcesResponse(errorCode, "Gagal mengirim link reset password");
        return;
      }

      // Jika berhasil
      handleProcesResponse("000", "Link reset password telah dikirim ke email");
    } catch (e) {
      handleProcesResponse("500", "Terjadi kesalahan sistem");
    } finally {
      _setLoading(false);
    }
  }

  void handleProcesResponse(String code, String message) {
    String title;
    String defaultMsg;
    String status;

    switch (code) {
      case "000":
        title = "Sukses";
        defaultMsg = "Proses berhasil";
        status = "success";
        break;
      case "400":
        title = "Input Tidak Valid";
        defaultMsg = "Email tidak valid";
        status = "warning";
        break;

      case "401":
        title = "Email Tidak Terdaftar";
        defaultMsg = "Email tidak ditemukan";
        status = "error";
        break;

      case "429":
        title = "Terlalu Banyak Permintaan";
        defaultMsg = "Terlalu banyak permintaan. Silakan coba lagi nanti.";
        status = "error";
        break;

      case "500":
        title = "Kesalahan Server";
        defaultMsg = "Terjadi kesalahan server";
        status = "error";
        break;
      default:
        title = "Gagal";
        defaultMsg = "Terjadi kesalahan tidak dikenal";
        status = "error";
        break;
    }

    GlobalVar.status = status;
    GlobalVar.errorTitle = title;
    GlobalVar.errorMessage = message.isNotEmpty ? message : defaultMsg;
    GlobalVar.popUpInfoBoxVisible = true;
    notifyListeners();
  }

  void closePopup() {
    GlobalVar.popUpInfoBoxVisible = false;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
