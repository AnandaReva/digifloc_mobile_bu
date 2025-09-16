import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/ui/loading_spinner_ui.dart';

import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/logic/pond_monitoring_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondMonitoringUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondMonitoringUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PondMonitoringLogic>(
      create: (context) {
        final logic = PondMonitoringLogic(
          context,
          currPondData: currPondData,
        );
        logic.init();
        return logic;
      },
      child: const PondMonitoringUiContent(),
    );
  }
}

class PondMonitoringUiContent extends StatelessWidget {
  const PondMonitoringUiContent({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Provider.of<PondMonitoringLogic>(context, listen: true);
    final sensor = logic.currSensorData;

    return LoadingSpinnerUi(
      child: Card(
        color: AppTheme.backgroundColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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

              if (!logic.isConnected) ...[
                /// === Kondisi tidak terkoneksi ===
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 48,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Tidak terhubung ke perangkat kolam",
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: logic.init,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Coba Lagi"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: AppTheme.backgroundColor,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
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
                    /// === Sensor Suhu Kolam ===
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.thermostat,
                        title: "Suhu Kolam",
                        value: sensor?.temperature != null
                            ? "${sensor!.temperature}°C"
                            : "NaN",
                        color: logic.getSensorTextColor("temperature"),
                      ),
                    ),

                    /// === Sensor PH Kolam ===
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.water_drop,
                        title: "PH Kolam",
                        value: sensor?.ph != null
                            ? sensor!.ph.toString()
                            : "NaN",
                        color: logic.getSensorTextColor("ph"),
                      ),
                    ),

                    /// === Sensor Arus Aerator ===
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.flash_on,
                        title: "Arus Aerator",
                        value: sensor?.current != null
                            ? "${sensor!.current}A"
                            : "NaN",
                        color: logic.getSensorTextColor("current"),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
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
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 32),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.grey)),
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
    );
  }
}
