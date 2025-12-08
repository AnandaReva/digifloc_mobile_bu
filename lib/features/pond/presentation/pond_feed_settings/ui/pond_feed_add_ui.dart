import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_feed_settings/logic/pond_feed_settings_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondFeedAddUi extends StatefulWidget {
  final PondFeedSettingsLogic logic;

  const PondFeedAddUi({super.key, required this.logic});

  @override
  State<PondFeedAddUi> createState() => _PondFeedAddUiState();
}

class _PondFeedAddUiState extends State<PondFeedAddUi> {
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
              title: const Text("Tambah Berat Pakan Baru"),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            backgroundColor: AppTheme.backgroundColor,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInstructionCard(),
                  const SizedBox(height: 20),
                  const Text(
                    "Masukkan berat Pakan",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Masukkan berat pakan (kg)",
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
                                logic.addFeed(val);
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

  Widget _buildInstructionCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "1. Jika membeli pakan dengan jenis dan merk yang sama.\n"
              "2. Biarkan pakan lama yang ada di kontainer.\n"
              "3. Tambahkan pakan yang sama ke dalam kontainer.\n"
              "4. Masukkan berat pakan yang ditambahkan",
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
