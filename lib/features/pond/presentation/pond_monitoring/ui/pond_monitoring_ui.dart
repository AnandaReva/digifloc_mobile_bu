import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/logic/pond_monitoring_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondMonitoringUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondMonitoringUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    // Provider PondMonitoringLogic sudah dibuat di parent PondDetailUi
    return const PondMonitoringUiContent();
  }
}

class PondMonitoringUiContent extends StatelessWidget {
  const PondMonitoringUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondMonitoringLogic>(context, listen: true);
    final sensor = logic.sensorData;

    // Inisialisasi logic jika belum connect
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!logic.isConnected && !logic.isLoading) {
        logic.init();
      }
    });

    return Card(
      color: AppTheme.backgroundColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "DigiSense",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            if (logic.isLoading) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
            ] else if (!logic.isConnected) ...[
              // Kondisi tidak terkoneksi
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        size: 48, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    const Text(
                      "Tidak terhubung ke perangkat kolam",
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: logic.reconnect,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Coba Lagi"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Connected state
              const Text(
                "Aktivitas Sensor",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  _SensorCard(
                    icon: Icons.thermostat,
                    title: "Suhu Kolam",
                    value: sensor?.temperature != null
                        ? "${sensor!.temperature?.toStringAsFixed(1)}°C"
                        : "NaN",
                    color: logic.getSensorTextColor("temperature"),
                  ),
                  _SensorCard(
                    icon: Icons.water_drop,
                    title: "PH Kolam",
                    value: sensor?.ph != null
                        ? sensor!.ph?.toStringAsFixed(1) ?? "NaN"
                        : "NaN",
                    color: logic.getSensorTextColor("ph"),
                  ),
                  _SensorCard(
                    icon: Icons.flash_on,
                    title: "Arus Aerator",
                    value: sensor?.current != null
                        ? "${sensor!.current?.toStringAsFixed(2)}A"
                        : "NaN",
                    color: logic.getSensorTextColor("current"),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Contoh tombol reset sensor yang memanggil confirm & info popup parent
              ElevatedButton(
                onPressed: logic.isLoading
                    ? null
                    : () async {
                        final confirmed = await logic.onShowConfirmPopup(
                          "Reset Sensor",
                          "Apakah Anda yakin ingin mereset data sensor?",
                        );
                        if (confirmed) {
                          logic.resetSensorData();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      logic.isLoading ? Colors.grey : AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: logic.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text("Reset Sensor"),
              ),

              const SizedBox(height: 8),

              // Refresh Button
              TextButton(
                onPressed: logic.isLoading ? null : logic.refresh,
                child: const Text(
                  'Refresh Data',
                  style: TextStyle(color: AppTheme.primaryColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SensorCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey[300]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryColor, size: 32),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
