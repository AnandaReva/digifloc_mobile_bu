import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:digifloc_mobile_service/components/parts/loadingSpinner.dart';
import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RealTimeMonitoringUI extends StatelessWidget {
  final Map<String, dynamic>? sensorsThreshold;

  const RealTimeMonitoringUI({super.key, required this.sensorsThreshold});
  // Logger.debug("RealTimeMonitoringUI - sensor treshhold form parent", "this.sensorsThreshold");

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RealTimeMonitoringLogic>(
      create: (context) {
        final logic = RealTimeMonitoringLogic(
          context,
          sensorsThreshold: sensorsThreshold,
        );
        logic.init();
        return logic;
      },
      child: Consumer<RealTimeMonitoringLogic>(
        builder: (context, logic, _) {
          return LoadingSpinnerUI(
            child: Card(
              color: GlobalVar.backgroundColor,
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
                      // === Kondisi tidak terkoneksi ===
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
                                backgroundColor: GlobalVar.primaryColor,
                                foregroundColor: GlobalVar.backgroundColor,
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
                          // === Sensor Suhu Kolam ===
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.thermostat,
                                    color: GlobalVar.primaryColor,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "Suhu Kolam",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${logic.currSensorData["temperature"] ?? "NaN"}°C",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: logic.getSensorTextColor(
                                        "temperature",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // === Sensor PH Kolam ===
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    color: GlobalVar.primaryColor,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "PH Kolam",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${logic.currSensorData["ph"] ?? "NaN"}",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: logic.getSensorTextColor("ph"),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // === Sensor Arus Aerator ===
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.flash_on,
                                    color: GlobalVar.primaryColor,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "Arus Aerator",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${logic.currSensorData["current"] ?? "NaN"}A",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: logic.getSensorTextColor(
                                        "current",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
        },
      ),
    );
  }
}
