import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/components/pond/pondDetailPage.dart';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class RealTimeMonitoringUI extends StatefulWidget {
  const RealTimeMonitoringUI({super.key});

  @override
  State<RealTimeMonitoringUI> createState() => _RealTimeMonitoringUIState();
}

class _RealTimeMonitoringUIState extends State<RealTimeMonitoringUI> {
  late final RealTimeMonitoringLogic logic;

  @override
  void initState() {
    super.initState();
    logic = RealTimeMonitoringLogic(context)..init();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logic,
      builder: (context, _) {
        return Card(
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
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),

                if (!logic.isConnected) ...[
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
                          onPressed: logic.reconnect,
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
                  _buildSensorCard(
                    title: "Aktivitas Sensor",
                    sensors: [
                      {
                        "icon": Icons.thermostat,
                        "label": "Suhu Kolam",
                        "value": logic.temperatureValue,
                        "unit": "°C",
                        "isWarning": false,
                      },
                      {
                        "icon": Icons.water_drop,
                        "label": "pH Kolam",
                        "value": logic.phValue,
                        "unit": "",
                        "isWarning": logic.isPhWarning,
                      },
                      {
                        "icon": Icons.flash_on,
                        "label": "Arus Aerator",
                        "value": logic.currentValue,
                        "unit": "A",
                        "isWarning": false,
                      },
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSensorCard({
    required String title,
    required List<Map<String, dynamic>> sensors,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: sensors.map((sensor) {
            final color = sensor["isWarning"] == true
                ? Colors.red
                : GlobalVar.primaryColor;

            return Expanded(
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
                    Icon(sensor["icon"], color: color, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      sensor["label"],
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sensor["value"],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if ((sensor["unit"] as String).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              sensor["unit"],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ================= LOGIC =================
class RealTimeMonitoringLogic extends ChangeNotifier {
  final BuildContext context;
  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  Map<String, dynamic> currSensorData = {};
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  bool _isDisposed = false;

  RealTimeMonitoringLogic(this.context);

  Future<void> init() async {
    try {
      final url = await getWsUrl();
      if (url == null) {
        _isConnected = false;
        notifyListeners();
        return;
      }

      _channel = WebSocketChannel.connect(Uri.parse(url));
      _wsSubscription = _channel!.stream.listen(
        (message) {
          if (_isDisposed) return;
          _isConnected = true;
          notifyListeners();
          Logger.debug("RealTimeMonitoringLogic", "Received: $message");
          _handleWsMessage(message);
        },
        onError: (err) {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.error("RealTimeMonitoringLogic", "WS error: $err");
        },
        onDone: () {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.debug("RealTimeMonitoringLogic", "WS closed");
        },
      );

      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) {
          _subscribe(GlobalVar.currPondId);
        }
      });
    } catch (e) {
      if (_isDisposed) return;
      _isConnected = false;
      notifyListeners();
      Logger.error("RealTimeMonitoringLogic", "WS init error: $e");
    }
  }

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

  Future<void> reconnect() async {
    await init();
  }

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
      _channel?.sink.add(json.encode(msg));
    } catch (e) {
      Logger.error("RealTimeMonitoringLogic", "Failed to send message: $e");
    }
  }

  void _handleWsMessage(dynamic message) {
    try {
      final decoded = json.decode(message);

      switch (decoded["type"]) {
        case "sensor_data":
          currSensorData = decoded["payload"] ?? {};
          notifyListeners();
          break;

        case "subscribe_response":
          final status = decoded["payload"]?["status"];
          if (status != "success") {
            Provider.of<PondDetailPageLogic>(
              context,
              listen: false,
            ).HandleProcessResponse("500", "Gagal terhubung ke perangkat");
            _disconnectWs();
          }
          break;

        case "message":
          final payload = decoded["payload"];
          final dataStr = payload?["data"];
          if (dataStr != null) {
            currSensorData = json.decode(dataStr);
            notifyListeners();
          }
          break;

        default:
          Logger.debug(
            "RealTimeMonitoringLogic",
            "Unhandled WS message type: ${decoded["type"]}",
          );
      }
    } catch (e) {
      Logger.error("RealTimeMonitoringLogic", "Failed to parse message: $e");
    }
  }

  void _disconnectWs() {
    _isConnected = false;
    if (!_isDisposed) notifyListeners();

    _wsSubscription?.cancel();
    _wsSubscription = null;

    _channel?.sink.close();
    _channel = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      _unsubscribe(GlobalVar.currPondId);
    } catch (_) {}
    _wsSubscription?.cancel();
    _wsSubscription = null;
    _channel?.sink.close();
    _channel = null;
    super.dispose();
  }

  // -------------------- Getter Data --------------------
  String get temperatureValue {
    final temp = currSensorData['temperature'];
    return temp != null ? temp.toString() : '-';
  }

  String get phValue {
    final ph = currSensorData['ph'];
    return ph != null ? ph.toString() : '-';
  }

  String get currentValue {
    final curr = currSensorData['current'];
    return curr != null ? curr.toString() : '-';
  }

  bool get isPhWarning =>
      (currSensorData['ph_status'] ?? 'normal').toString() == 'warning';

  static String? getBaseWsUrl() {
    return Utils.getEnv("BASE_WS_URL", required: true);
  }
}
