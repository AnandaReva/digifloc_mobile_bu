import "package:digifloc_mobile_service/components/auth/login.dart";
import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/business/auth/resetPasswordLogic.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";

class ResetPasswordScreenUI extends StatefulWidget {
  const ResetPasswordScreenUI({super.key});

  @override
  State<ResetPasswordScreenUI> createState() => _ResetPasswordScreenUIState();
}

class _ResetPasswordScreenUIState extends State<ResetPasswordScreenUI> {
  final ResetPasswordLogic _logic = ResetPasswordLogic();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    // Restore status bar when leaving this screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, 
        overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Logger.debug("ResetPasswordScreenUI", "📍 ResetPasswordScreenUI loaded");
    
    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          children: [
            // Top section with background image (60% of screen)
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

            // Bottom section with reset password form (40% of screen)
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
                    // Back button and title
                    Stack(
                      children: [
                        // Back button positioned on the left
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
                        // Centered title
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

                    // Description text
                    Text(
                      'Masukkan email Anda untuk menerima link reset password',
                      style: TextStyle(
                        fontSize: GlobalVar.fontSizeRegular,
                        color: GlobalVar.textSecondary,
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: GlobalVar.paddingXL),

                    // Email field
                    Text(
                      'Email',
                      style: TextStyle(
                        fontSize: GlobalVar.fontSizeRegular,
                        fontWeight: FontWeight.w500,
                        color: GlobalVar.textPrimary,
                      ),
                    ),
                    SizedBox(height: GlobalVar.paddingSmall),
                    TextField(
                      controller: _emailController,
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
                            color: GlobarVar.primaryColor,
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

                    const Spacer(),

                    // Send reset link button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                final email = _emailController.text.trim();

                                if (email.isEmpty) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Mohon masukkan email'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                  return;
                                }

                                if (!email.contains('@')) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Format email tidak valid'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                  return;
                                }

                                setState(() {
                                  _isLoading = true;
                                });

                                try {
                                  await _logic.submitResetRequest(email);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Link reset password telah dikirim ke email Anda'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Gagal mengirim reset link: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                  }
                                }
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
                        child: _isLoading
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
                                  fontSize: GlobalVar.fontSizeMedium,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: GlobalVar.paddingLarge),

                    // Back to login link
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
    );
  }
}

