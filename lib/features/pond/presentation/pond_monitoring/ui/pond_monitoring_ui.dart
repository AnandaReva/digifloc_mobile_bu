import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/features/pond/presentation/pond_monitoring/logic/pond_monitoring_logic.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondMonitoringUi extends StatelessWidget {
  final Map<String, dynamic> currPondData;

  const PondMonitoringUi({super.key, required this.currPondData});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PondMonitoringLogic(currPondData: currPondData),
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

    // Inisialisasi logic jika belum connect
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!logic.isConnected) {
        logic.init(context);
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

            if (!logic.isConnected) ...[
              // Kondisi tidak terkoneksi
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    const Text(
                      "Tidak terhubung ke perangkat kolam",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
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
              // const Text(
              //   "Aktivitas Sensor",
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.bold,
              //   ),
              // ),
              const SizedBox(height: 16),

              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.thermostat,
                        title: "Suhu Kolam",
                        value: sensor?.temperature != null
                            ? "${sensor!.temperature?.toStringAsFixed(1)}°C"
                            : "NaN",
                        color: logic.getSensorTextColor("temperature"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.water_drop,
                        title: "PH Kolam",
                        value: sensor?.ph != null
                            ? sensor!.ph?.toStringAsFixed(1) ?? "NaN"
                            : "NaN",
                        color: logic.getSensorTextColor("ph"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.bubble_chart,
                        title: "Oksigen Terlarut",
                        value: sensor?.dissolvedOxygen != null
                            ? "${sensor!
                                .dissolvedOxygen?.toStringAsFixed(2)} ppm"
                            : "NaN",
                        color: logic.getSensorTextColor("dissolvedOxygen"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SensorCard(
                        icon: Icons.bolt,
                        title: "Arus Aerator",
                        value: sensor?.current != null
                            ? "${sensor!.current?.toStringAsFixed(2)}A"
                            : "NaN",
                        color: logic.getSensorTextColor("current"),
                      ),
                    ),
                    // _SensorCard(
                    //   icon: Icons.flash_on,
                    //   title: "Arus Aerator",
                    //   value: sensor?.current != null
                    //       ? "${sensor!.current?.toStringAsFixed(1)}A"
                    //       : "NaN",
                    //   color: logic.getSensorTextColor("current"),
                    // ),
                  ],
                ),
              ),
              // const SizedBox(height: 16),

              // Tombol reset sensor (popup confirm & info ditangani di logic)
              // ElevatedButton(
              //   onPressed: () => logic.resetSensorData(),
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: AppTheme.primaryColor,
              //     foregroundColor: AppTheme.backgroundColor,
              //     minimumSize: const Size(double.infinity, 48),
              //     shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(15)),
              //   ),
              //   child: const Text("Reset Sensor"),
              // ),

              const SizedBox(height: 8),

              // // Refresh Button
              // TextButton(
              //   onPressed: logic.refresh,
              //   child: const Text(
              //     'Refresh Data',
              //     style: TextStyle(color: AppTheme.primaryColor),
              //   ),
              // ),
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 28),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
