import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/logic/pond_feed_settings_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedSettingsUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondFeedSettingsUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondFeedSettingsLogic(currPondData: currPondData),
      child: const PondFeedSettingsUiContent(),
    );
  }
}

class PondFeedSettingsUiContent extends StatelessWidget {
  const PondFeedSettingsUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = context.watch<PondFeedSettingsLogic>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      logic.setContext(context);
    });

    return Card(
      color: AppTheme.backgroundColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Pengaturan Pakan",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            _buildMenuButton(
              context,
              "Kalibrasi Berat Pakan",
              logic.navigateToCalibration,
            ),
            const SizedBox(height: 12),
            _buildMenuButton(
              context,
              "Ganti Berat Pakan Baru",
              logic.navigateToChangeFeed,
            ),
            const SizedBox(height: 12),
            _buildMenuButton(
              context,
              "Tambah Berat Pakan Baru",
              logic.navigateToAddFeed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String title,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: const BorderSide(color: AppTheme.primaryColor),
          ),
          elevation: 0,
        ),
        child: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
