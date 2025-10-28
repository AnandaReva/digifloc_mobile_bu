
import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/config/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';


class OnboardingUi extends StatefulWidget {
  const OnboardingUi({super.key});

  @override
  State<OnboardingUi> createState() => _OnboardingUiState();
}

class _OnboardingUiState extends State<OnboardingUi> {
  @override
  void dispose() {
    // Restore status bar when leaving this screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, 
        overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Logger.debug("OnboardingUi", "📍 OnboardingUi loaded");

    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          children: [
            Expanded(
              flex: 7,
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

            // Bottom section with content (30% of screen)
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.paddingXL + 8,
                  AppTheme.paddingXL,
                  AppTheme.paddingXL + 8,
                  AppTheme.paddingXL + 8,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      //APP VERSION
                      children: [
                        Text(
                        'v${AppConstants.appVersion}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),

                        // DigiFloc title
                        const Text(
                          'DigiFloc',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),

                        const SizedBox(height: AppTheme.paddingSmall),

                        // Welcome message
                        const Text(
                          'Selamat datang',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeLarge,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: AppTheme.paddingSmall),

                        // Description
                        const Text(
                          'Atur jadwal pemberian pakan dan monitoring kolam kamu melalui DigiFloc',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeRegular,
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),

                    // Login Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () {
                          context.go('/login');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: AppTheme.primaryColor,
                          side: const BorderSide(
                            color: Color(0xFFE0E0E0),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.paddingXL,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeMedium,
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

