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

// ================= LOGIC =================
class RealTimeMonitoringLogic extends ChangeNotifier {
  RealTimeMonitoringLogic(this.context, {this.sensorsThreshold});

  final BuildContext context;

  StreamSubscription? _wsSubscription;
  Map<String, dynamic> currSensorData = {};
  Map<String, dynamic>? sensorsThreshold;

  bool _isConnected = false;
  bool _isDisposed = false;

  bool get isConnected => _isConnected;

  // ============================================================
  // ===========  SENSOR CHECKING & COLOR LOGIC  ================
  // ============================================================

  Color getSensorTextColor(String key) {
    final value = currSensorData[key];
    if (value == null) return Colors.grey;

    final double? val = double.tryParse(value.toString());
    if (val == null) return Colors.grey;

    switch (key) {
      case "temperature":
        final minTh = sensorsThreshold?["temperature_min_th"];
        final maxTh = sensorsThreshold?["temperature_max_th"];
        if (minTh == null || maxTh == null) {
          return GlobalVar.warningColor;
        }
        if (val < minTh || val > maxTh) {
          return GlobalVar.dangerColor;
        }
        break;

      case "ph":
        final minTh = sensorsThreshold?["ph_min_th"];
        final maxTh = sensorsThreshold?["ph_max_th"];
        if (minTh == null || maxTh == null) {
          return GlobalVar.warningColor;
        }
        if (val < minTh || val > maxTh) {
          return GlobalVar.dangerColor;
        }
        break;

      case "current":
        final minTh = sensorsThreshold?["current_min_th"];
        final maxTh = sensorsThreshold?["current_max_th"];
        if (minTh == null || maxTh == null) {
          return GlobalVar.warningColor;
        }
        if (val < minTh || val > maxTh) {
          return GlobalVar.dangerColor;
        }
        break;
    }

    return Colors.black; // ✅ normal
  }

  // ============================================================
  // ================ 1. INIT & LIFECYCLE =======================
  // ============================================================

  /// Inisialisasi lifecycle
  Future<void> init() async {
    
    Logger.debug("realTimeMonitoringLogic - init - sensorsThreshold: ", sensorsThreshold );
    await connectPond();


  }

  /// Connect ke WS & subscribe pond
  Future<void> connectPond() async {
    LoadingSpinnerLogic.show();

    try {
      final url = await getWsUrl();
      if (url == null) {
        _isConnected = false;
        notifyListeners();
        return;
      }

      // Tutup WS lama
      if (GlobalVar.ws != null) {
        await _wsSubscription?.cancel();
        try {
          GlobalVar.ws!.close();
        } catch (_) {}
        GlobalVar.ws = null;
      }

      Logger.debug("RealTimeMonitoringLogic", "Make new WS conn...");
      GlobalVar.ws = await WebSocket.connect(url);
      GlobalVar.ws!.pingInterval = const Duration(seconds: 30);

      // Cancel subscription lama
      await _wsSubscription?.cancel();

      // Listen WebSocket global
      _wsSubscription = GlobalVar.ws!.listen(
        (message) {
          if (_isDisposed) return;
          _isConnected = true;
          notifyListeners();
          Logger.debug("RealTimeMonitoringLogic", "Received message: $message");
          _handleWsMessage(message);
        },
        onError: (err) {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.error("RealTimeMonitoringLogic", "WS error: $err");
          _reconnectWithDelay();
        },
        onDone: () {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.debug("RealTimeMonitoringLogic", "WS closed");
          _reconnectWithDelay();
        },
      );

      // Subscribe setelah WS siap
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) {
          _subscribe(GlobalVar.currPondId);
        }
      });
    } catch (e) {
      if (_isDisposed) return;
      _isConnected = false;
      notifyListeners();
      Logger.error("RealTimeMonitoringLogic", "WS connect error: $e");
      _reconnectWithDelay();
    } finally {
      LoadingSpinnerLogic.hide();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      _unsubscribe(GlobalVar.currPondId);
    } catch (_) {}
    _wsSubscription?.cancel();
    _wsSubscription = null;
    super.dispose();
  }

  // ============================================================
  // ============= 2. WEBSOCKET CONNECTION HANDLING =============
  // ============================================================

  Future<String?> getSessionId() async {
    try {
      return await SharedPreference.getLocalStorage("session_id");
    } catch (e) {
      Logger.error("RealTimeMonitoringLogic", "Failed to get session_id: $e");
      return null;
    }
  }

  Future<String?> getWsUrl() async {
    final baseUrl = getBaseWsUrl();
    if (baseUrl == null || baseUrl.isEmpty) return null;

    final sessionId = await getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      Logger.error("RealTimeMonitoringLogic", "session_id is null or empty");
      return null;
    }

    final url = "${baseUrl}user-connect?session_id=$sessionId";
    Logger.debug("RealTimeMonitoringLogic", "WS URL: $url");
    return url;
  }

  static String? getBaseWsUrl() {
    return Utils.getEnv("BASE_WS_URL", required: true);
  }

  Future<void> _reconnectWithDelay() async {
    if (_isDisposed) return;
    Logger.debug("RealTimeMonitoringLogic", "Reconnect...");
    // await Future.delayed(const Duration(seconds: 3));
    await connectPond();
  }

  void _disconnectWs() {
    _isConnected = false;
    if (!_isDisposed) notifyListeners();
    _wsSubscription?.cancel();
    _wsSubscription = null;
  }

  // ============================================================
  // ================ 3. WEBSOCKET MESSAGING ====================
  // ============================================================

  void _subscribe(int pondId) {
    _sendWsMessage({
      "type": "subscribe",
      "payload": {"pond_id": pondId},
    });
  }

  void _unsubscribe(int pondId) {
    _sendWsMessage({
      "type": "unsubscribe",
      "payload": {"pond_id": pondId},
    });
  }

  void _sendWsMessage(Map<String, dynamic> msg) {
    try {
      if (GlobalVar.ws != null && GlobalVar.ws!.readyState == WebSocket.open) {
        GlobalVar.ws!.add(json.encode(msg));
      } else {
        Logger.error("RealTimeMonitoringLogic", "WS belum terhubung!");
      }
    } catch (e) {
      Logger.error("RealTimeMonitoringLogic", "Failed to send message: $e");
    }
  }

  void _handleWsMessage(dynamic message) {
    try {
      final decoded = json.decode(message);

      switch (decoded["type"]) {
        case "sensor_data":
          final payload = decoded["payload"];
          if (payload != null) {
            final rawData = payload["data"];
            if (rawData is String) {
              currSensorData = json.decode(rawData);
            } else if (rawData is Map) {
              currSensorData = Map<String, dynamic>.from(rawData);
            }
          }
          notifyListeners();
          break;

        case "subscribe_response":
          final payload = decoded["payload"];
          final status = payload?["status"];
          if (status != "success") {
            final errorMessage =
                payload?["desc"] ?? "Gagal terhubung ke perangkat";
            if (context.mounted) {
              Provider.of<PondDetailPageLogic>(
                context,
                listen: false,
              ).HandleProcessResponse("500", errorMessage);
            }
            _disconnectWs();
          }
          break;

        case "unsubscribe":
          final payload = decoded["payload"];
          final description = payload?["description"] ?? "Pond disconnected";
          Logger.info(
            "RealTimeMonitoringLogic",
            "Unsubscribe received: $description",
          );

          // --- Step 1: Update status & sensor ---
          currSensorData = {}; // Kosongkan sensor
          _isConnected = false;

          // --- Step 2: Cancel subscription & WS instance ---
          _wsSubscription?.cancel();
          _wsSubscription = null;
          GlobalVar.ws = null;

          notifyListeners(); // Agar UI update otomatis

          // --- Step 3: Optional: tampilkan response / notifikasi ---
          if (context.mounted) {
            Provider.of<PondDetailPageLogic>(
              context,
              listen: false,
            ).HandleProcessResponse("403", "Diputus oleh server");
          }
          break;

        default:
          Logger.debug(
            "RealTimeMonitoringLogic",
            "Unhandled WS type: ${decoded["type"]}",
          );
      }
    } catch (e) {
      Logger.error("RealTimeMonitoringLogic", "Failed to parse message: $e");
    }
  }
}
