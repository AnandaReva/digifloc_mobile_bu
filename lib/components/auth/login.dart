// lib/components/auth/login.dart


import "package:digifloc_mobile_service/config/appInfo.dart";
import "package:digifloc_mobile_service/globalVar.dart";
import "package:digifloc_mobile_service/logger/logger.dart";
import "package:digifloc_mobile_service/business/auth/loginLogic.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";

class LoginScreenUI extends StatefulWidget {
  const LoginScreenUI({super.key});

  @override
  State<LoginScreenUI> createState() => _LoginScreenUIState();
}

class _LoginScreenUIState extends State<LoginScreenUI> {
  final LoginLogic _logic = LoginLogic();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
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
    Logger.debug("LoginScreenUI", "📍 LoginScreenUI loaded");
    
    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    
    return Scaffold(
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
                      controller: _usernameController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan nama pengguna',
                        hintStyle: TextStyle(color: GlobalVar.textSecondary),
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
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        hintText: '• • • • • • • •',
                        hintStyle: TextStyle(
                          color: GlobalVar.textSecondary,
                          fontSize: GlobalVar.fontSizeMedium,
                        ),
                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                          child: Icon(
                            _isPasswordVisible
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
                          borderSide: BorderSide(
                            color: GlobarVar.primaryColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      style: TextStyle(fontSize: GlobalVar.fontSizeRegular),
                    ),

                    SizedBox(height: GlobalVar.paddingXL),

                    // Login button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                final username = _usernameController.text;
                                final password = _passwordController.text;

                                if (username.isEmpty || password.isEmpty) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Mohon isi semua field'),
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
                                  await _logic.submitLogin(username, password);
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Login gagal: ${e.toString()}',
                                        ),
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
                          _logic.toResetPasswordPage();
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
    );
  }
}

class GlobarVar {
  static const Color primaryColor = GlobalVar.primaryColor;
  static const Color textPrimary = GlobalVar.textPrimary;
  static const double fontSizeLarge = GlobalVar.fontSizeLarge;

  // Add other static variables as needed
}

class AppVersion {
  final String _appVersion = AppInfo.getAppVersion;

  String get appVersion => _appVersion;
}