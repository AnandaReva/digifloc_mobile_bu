import 'dart:async';
import 'dart:convert';
import 'package:digifloc_mobile_service/globalVar.dart';
import 'package:digifloc_mobile_service/logger/logger.dart';
import 'package:digifloc_mobile_service/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// ================= UI Wrapper =================
class RealTimeMonitoringUI extends StatelessWidget {
  const RealTimeMonitoringUI({super.key});

  @override
  Widget build(BuildContext context) {
    return const RealTimeMonitoringUIContent();
  }
}

// ================= UI Content =================
class RealTimeMonitoringUIContent extends StatefulWidget {
  const RealTimeMonitoringUIContent({super.key});

  @override
  State<RealTimeMonitoringUIContent> createState() =>
      _RealTimeMonitoringUIContentState();
}

class _RealTimeMonitoringUIContentState
    extends State<RealTimeMonitoringUIContent> {
  late final RealTimeMonitoringLogic logic;

  @override
  void initState() {
    super.initState();
    logic = RealTimeMonitoringLogic()..init();
    logic.addListener(_onLogicUpdate);
  }

  void _onLogicUpdate() => setState(() {});

  @override
  void dispose() {
    logic.removeListener(_onLogicUpdate);
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!logic.isConnected) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            const Text("Tidak terhubung ke perangkat kolam"),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => logic.reconnect(),
              icon: const Icon(Icons.refresh),
              label: const Text("Coba Lagi"),
            ),
          ],
        ),
      );
    }

    // jika terhubung → tampil normal
    return _buildSensorCard(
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
    );
  }

  Widget _buildSensorCard({
    required String title,
    String? subtitle,
    required List<Map<String, dynamic>> sensors,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey[600])),
            ],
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
        ),
      ),
    );
  }
}

// ================= Logic =================
class RealTimeMonitoringLogic extends ChangeNotifier {
  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  Map<String, dynamic> currSensorData = {};

  bool _isConnected = false;

  bool get isConnected => _isConnected;

  bool _isDisposed = false;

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

      // subscribe setelah connect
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
      final sessionId = await SharedPreference.getLocalStorage("session_id");
      return sessionId;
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

  ////////////////////// PUBSUB //////////////////////////

  void _subscribe(int pondId) {
    final payload = {
      "type": "subscribe",
      "payload": {"pond_id": pondId},
    };
    _sendWsMessage(payload);
  }

  void _unsubscribe(int pondId) {
    final payload = {
      "type": "unsubscribe",
      "payload": {"pond_id": pondId},
    };
    _sendWsMessage(payload);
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

      Logger.debug("_handleWsMessage - decoded: ", decoded);

      switch (decoded["type"]) {
        case "sensor_data":
          currSensorData = decoded["payload"] ?? {};
          notifyListeners();
          break;

        case "subscribe_response":
          final status = decoded["payload"]?["status"];
          if (status != "success") {
            Logger.error(
              "RealTimeMonitoringLogic",
              "Failed to subscribe: ${decoded["payload"]?["desc"]}",
            );
            _disconnectWs();
          }
          break;

        case "unsubscribe":
          final status = decoded["payload"]?["status"];
          final desc = decoded["payload"]?["description"];
          final unitId = decoded["payload"]?["unit_id"];

          Logger.info(
            "RealTimeMonitoringLogic",
            "Unsubscribed from unit $unitId: $desc",
          );

          // kalau status sukses → disconnect socket
          if (status == "success") {
            _disconnectWs();
          }
          break;

        case "message":
          final payload = decoded["payload"];
          final dataStr = payload?["data"];
          if (dataStr != null) {
            final sensorJson = json.decode(dataStr); // decode string JSON
            currSensorData = sensorJson;
            notifyListeners();
            Logger.debug(
              "RealTimeMonitoringLogic",
              "Parsed sensor data: $currSensorData",
            );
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

  // void _disconnectWs() {
  //   _isConnected = false;
  //   notifyListeners();

  //   if (_channel != null) {
  //     _unsubscribe(GlobalVar.currPondId);
  //     Future.delayed(const Duration(milliseconds: 300), () {
  //       _channel?.sink.close();
  //       _channel = null;
  //     });
  //   }
  // }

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
    } catch (_) {
      // ignore kalau gagal kirim unsubscribe
    }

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

/*

{
		"type" 	 : "subcribe",
		"payload":  {
			"user_id" : 1, // from
			"pond_id" : 45, // to
		}
	}


	{
		"type" 	 : "unsubscribe",
		"payload":  {
			"user_id" :  1 , // From
			"pond_id" : 45, / to
		}
	}


 	{
		"type" 	 : "unsubcribe_response",
		"payload":  {
			"pond_id" : 45, // from
			"status" : "error", // Success or Failed
			"message": "Failed to unsubscribe"
		}
	}


	{
		"type" 	 : "update_response",
		"payload":  {
			"pond_id" : 45, // from
			"status" : "error", // Success or Failed
			"message": "Failed to update"
		}
	}
 */
