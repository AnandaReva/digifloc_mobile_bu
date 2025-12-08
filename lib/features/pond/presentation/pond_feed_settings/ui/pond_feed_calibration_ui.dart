import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/logic/pond_feed_settings_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedCalibrationUi extends StatefulWidget {
  final PondFeedSettingsLogic logic;

  const PondFeedCalibrationUi({super.key, required this.logic});

  @override
  State<PondFeedCalibrationUi> createState() => _PondFeedCalibrationUiState();
}

class _PondFeedCalibrationUiState extends State<PondFeedCalibrationUi> {
  final TextEditingController _weightController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.logic,
      child: Consumer<PondFeedSettingsLogic>(
        builder: (context, logic, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text("Kalibrasi Berat Pakan"),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            backgroundColor: AppTheme.backgroundColor,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInstructionCard(logic),
                  const SizedBox(height: 20),
                  const Text(
                    "Masukkan rata-rata berat pakan",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Masukkan hasil kalibrasi (gram)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: logic.isLoading
                          ? null
                          : () {
                              final val = double.tryParse(_weightController.text);
                              if (val != null) {
                                logic.saveCalibration(val);
                              } else {
                                logic.showPopup(
                                  status: "warning",
                                  title: "Input Salah",
                                  message: "Masukkan angka yang valid",
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: logic.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text("Simpan"),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInstructionCard(PondFeedSettingsLogic logic) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "1. Tekan tombol 'Kalibrasi' untuk mengeluarkan pakan dalam sekali pelontaran.\n"
              "2. Lakukan Sebanyak 3 kali pelontaran.\n"
              "3. Hitung rata-rata berat pakan yang dikeluarkan.\n"
              "4. Masukkan berat pakan ke dalam isian",
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: logic.isLoading ? null : logic.calibrateFeed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text("Kalibrasi"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
