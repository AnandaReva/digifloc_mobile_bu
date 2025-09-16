import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/sharedfPreference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/pond_detail/model/pond_sensors_treshold_model.dart';
import 'package:digifloc_mobile_service/features/pond/pond_monitoring/model/pond_monitoring_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondMonitoringLogic extends ChangeNotifier {
  PondMonitoringLogic(
    this.context, {
    required this.currPondData,
  });

  final BuildContext context;
  final Map<String, dynamic> currPondData;

  StreamSubscription? _wsSubscription;


  PondMonitoringModel? currSensorData;

  /// ✅ Model threshold (diambil dari currPondData)
  PondSensorsTresholdModel? get sensorsThreshold {
    try {
      Logger.debug(
        "[PondMonitoringLogic] - sensorsThreshold getter",
        "Getting sensors threshold from currPondData, keys: ${currPondData.keys}"
      );
      
      // Coba parse sensors threshold dari currPondData
      if (currPondData.isNotEmpty) {
        final threshold = PondSensorsTresholdModel.fromJson(currPondData);
        Logger.debug(
          "[PondMonitoringLogic] - sensorsThreshold getter",
          "Successfully parsed threshold: ${threshold.toJson()}"
        );
        return threshold;
      }
      
      Logger.warning(
        "[PondMonitoringLogic] - sensorsThreshold getter",
        "currPondData is empty, returning null"
      );
      return null;
    } catch (e, stackTrace) {
      Logger.error(
        "[PondMonitoringLogic] - sensorsThreshold getter",
        "Error parsing sensors threshold: $e\nStack: $stackTrace"
      );
      return null;
    }
  }

  // Getter untuk pond ID dari currPondData
  int get currPondId {
    try {
      final pondId = currPondData['id'] as int?;
      Logger.debug(
        "[PondMonitoringLogic] - currPondId getter",
        "Pond ID from currPondData: ${pondId ?? 'null'}"
      );
      return pondId ?? 0;
    } catch (e) {
      Logger.error(
        "[PondMonitoringLogic] - currPondId getter",
        "Error getting pond ID: $e"
      );
      return 0;
    }
  }

  bool _isConnected = false;
  bool _isDisposed = false;

  bool get isConnected => _isConnected;

  // ============================================================
  // ===========  SENSOR CHECKING & COLOR LOGIC  ================
  // ============================================================

  Color getSensorTextColor(String key) {
    Logger.debug(
      "[PondMonitoringLogic] - getSensorTextColor",
      "Checking color for key: $key, currSensorData: ${currSensorData != null}, sensorsThreshold: ${sensorsThreshold != null}"
    );

    if (currSensorData == null || sensorsThreshold == null) {
      Logger.debug(
        "[PondMonitoringLogic] - getSensorTextColor",
        "Returning grey - missing data"
      );
      return Colors.grey;
    }

    double? val;
    switch (key) {
      case "temperature":
        val = currSensorData!.temperature;
        Logger.debug(
          "[PondMonitoringLogic] - getSensorTextColor",
          "Temperature value: $val, threshold min: ${sensorsThreshold!.temperatureMin}, max: ${sensorsThreshold!.temperatureMax}"
        );
        if (val == null) return Colors.grey;
        if (val < sensorsThreshold!.temperatureMin ||
            val > sensorsThreshold!.temperatureMax) {
          Logger.debug(
            "[PondMonitoringLogic] - getSensorTextColor",
            "Temperature out of range - returning danger color"
          );
          return AppTheme.dangerColor;
        }
        break;

      case "ph":
        val = currSensorData!.ph;
        Logger.debug(
          "[PondMonitoringLogic] - getSensorTextColor",
          "pH value: $val, threshold min: ${sensorsThreshold!.phMin}, max: ${sensorsThreshold!.phMax}"
        );
        if (val == null) return Colors.grey;
        if (val < sensorsThreshold!.phMin || val > sensorsThreshold!.phMax) {
          Logger.debug(
            "[PondMonitoringLogic] - getSensorTextColor",
            "pH out of range - returning danger color"
          );
          return AppTheme.dangerColor;
        }
        break;

      case "current":
        val = currSensorData!.current;
        Logger.debug(
          "[PondMonitoringLogic] - getSensorTextColor",
          "Current value: $val, threshold min: ${sensorsThreshold!.currentMin}, max: ${sensorsThreshold!.currentMax}"
        );
        if (val == null) return Colors.grey;
        if (val < sensorsThreshold!.currentMin ||
            val > sensorsThreshold!.currentMax) {
          Logger.debug(
            "[PondMonitoringLogic] - getSensorTextColor",
            "Current out of range - returning danger color"
          );
          return AppTheme.dangerColor;
        }
        break;
        
      default:
        Logger.warning(
          "[PondMonitoringLogic] - getSensorTextColor",
          "Unknown key: $key - returning black"
        );
    }

    Logger.debug(
      "[PondMonitoringLogic] - getSensorTextColor",
      "Value normal - returning black for key: $key"
    );
    return Colors.black; // ✅ normal
  }

  // ============================================================
  // ================ 1. INIT & LIFECYCLE =======================
  // ============================================================

  Future<void> init() async {
    Logger.debug(
      "[PondMonitoringLogic] - init",
      "START - currPondData keys: ${currPondData.keys}, pondId: $currPondId"
    );
    
    Logger.debug(
      "[PondMonitoringLogic] - init",
      "sensorsThreshold from currPondData: ${sensorsThreshold?.toJson()}"
    );
    
    await connectPond();
    Logger.debug("[PondMonitoringLogic] - init", "END");
  }

  /// Connect ke WS & subscribe pond
  Future<void> connectPond() async {
    Logger.debug(
      "[PondMonitoringLogic] - connectPond",
      "START - pondId: $currPondId, isConnected: $_isConnected"
    );
    
    LoadingSpinnerLogic.show();

    try {
      final url = await getWsUrl();
      if (url == null) {
        Logger.error(
          "[PondMonitoringLogic] - connectPond",
          "WebSocket URL is null"
        );
        _isConnected = false;
        notifyListeners();
        return;
      }

      // Gunakan wsInstance dari model jika ada
      if (currSensorData?.wsInstance != null) {
        Logger.debug(
          "[PondMonitoringLogic] - connectPond",
          "Closing existing WS connection"
        );
        await _wsSubscription?.cancel();
        try {
          currSensorData!.wsInstance!.close();
        } catch (e) {
          Logger.error(
            "[PondMonitoringLogic] - connectPond",
            "Error closing WS: $e"
          );
        }
        currSensorData!.wsInstance = null;
      }

      Logger.debug("[PondMonitoringLogic] - connectPond", "Creating new WS connection...");
      currSensorData ??= PondMonitoringModel();
      currSensorData!.wsInstance = await WebSocket.connect(url);
      currSensorData!.wsInstance!.pingInterval = const Duration(seconds: 30);

      // Cancel subscription lama
      await _wsSubscription?.cancel();

      // Listen WebSocket global
      _wsSubscription = currSensorData!.wsInstance!.listen(
        (message) {
          if (_isDisposed) {
            Logger.warning(
              "[PondMonitoringLogic] - connectPond",
              "Logic disposed, ignoring message"
            );
            return;
          }
          _isConnected = true;
          notifyListeners();
          Logger.debug("[PondMonitoringLogic] - connectPond", "Received WS message: $message");
          _handleWsMessage(message);
        },
        onError: (err) {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.error("[PondMonitoringLogic] - connectPond", "WS error: $err");
          _reconnectWithDelay();
        },
        onDone: () {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.debug("[PondMonitoringLogic] - connectPond", "WS connection closed");
          _reconnectWithDelay();
        },
      );

      // Subscribe setelah WS siap
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) {
          Logger.debug(
            "[PondMonitoringLogic] - connectPond",
            "Subscribing to pondId: $currPondId"
          );
          _subscribe(currPondId);
        } else {
          Logger.warning(
            "[PondMonitoringLogic] - connectPond",
            "Logic disposed, skipping subscribe"
          );
        }
      });
    } catch (e, stackTrace) {
      if (_isDisposed) return;
      _isConnected = false;
      notifyListeners();
      Logger.error(
        "[PondMonitoringLogic] - connectPond",
        "WS connect error: $e\nStack: $stackTrace"
      );
      _reconnectWithDelay();
    } finally {
      LoadingSpinnerLogic.hide();
      Logger.debug("[PondMonitoringLogic] - connectPond", "END");
    }
  }

  @override
  void dispose() {
    Logger.debug(
      "[PondMonitoringLogic] - dispose",
      "Disposing logic for pondId: $currPondId"
    );
    
    _isDisposed = true;
    try {
      _unsubscribe(currPondId);
    } catch (e) {
      Logger.error(
        "[PondMonitoringLogic] - dispose",
        "Error during unsubscribe: $e"
      );
    }
    _wsSubscription?.cancel();
    _wsSubscription = null;
    
    Logger.debug("[PondMonitoringLogic] - dispose", "Logic disposed successfully");
    super.dispose();
  }

  // ============================================================
  // ============= 2. WEBSOCKET CONNECTION HANDLING =============
  // ============================================================

  Future<String?> getSessionId() async {
    Logger.debug("[PondMonitoringLogic] - getSessionId", "Getting session ID");
    try {
      final sessionId = await SharedPreference.getLocalStorage("session_id");
      Logger.debug(
        "[PondMonitoringLogic] - getSessionId",
        "Session ID: ${sessionId ?? 'null'}"
      );
      return sessionId;
    } catch (e) {
      Logger.error("[PondMonitoringLogic] - getSessionId", "Failed to get session_id: $e");
      return null;
    }
  }

  Future<String?> getWsUrl() async {
    Logger.debug("[PondMonitoringLogic] - getWsUrl", "Building WebSocket URL");
    
    final baseUrl = getBaseWsUrl();
    if (baseUrl == null || baseUrl.isEmpty) {
      Logger.error(
        "[PondMonitoringLogic] - getWsUrl",
        "Base WS URL is null or empty"
      );
      return null;
    }

    final sessionId = await getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      Logger.error(
        "[PondMonitoringLogic] - getWsUrl",
        "session_id is null or empty"
      );
      return null;
    }

    final url = "${baseUrl}user-connect?session_id=$sessionId";
    Logger.debug("[PondMonitoringLogic] - getWsUrl", "Final WS URL: $url");
    return url;
  }

  static String? getBaseWsUrl() {
    final baseUrl = Utils.getEnv("BASE_WS_URL", required: true);
    Logger.debug(
      "[PondMonitoringLogic] - getBaseWsUrl",
      "BASE_WS_URL from env: $baseUrl"
    );
    return baseUrl;
  }

  Future<void> _reconnectWithDelay() async {
    if (_isDisposed) {
      Logger.warning(
        "[PondMonitoringLogic] - _reconnectWithDelay",
        "Logic disposed, skipping reconnect"
      );
      return;
    }
    
    Logger.debug(
      "[PondMonitoringLogic] - _reconnectWithDelay",
      "Scheduling reconnect in 3 seconds for pondId: $currPondId"
    );
    
    await Future.delayed(const Duration(seconds: 3));
    
    if (!_isDisposed) {
      Logger.debug(
        "[PondMonitoringLogic] - _reconnectWithDelay",
        "Executing reconnect..."
      );
      await connectPond();
    }
  }

  void _disconnectWs() {
    Logger.debug(
      "[PondMonitoringLogic] - _disconnectWs",
      "Disconnecting WebSocket for pondId: $currPondId"
    );
    
    _isConnected = false;
    if (!_isDisposed) notifyListeners();
    
    _wsSubscription?.cancel();
    _wsSubscription = null;
    
    if (currSensorData?.wsInstance != null) {
      try {
        currSensorData!.wsInstance!.close();
        Logger.debug(
          "[PondMonitoringLogic] - _disconnectWs",
          "WebSocket closed successfully"
        );
      } catch (e) {
        Logger.error(
          "[PondMonitoringLogic] - _disconnectWs",
          "Error closing WebSocket: $e"
        );
      }
      currSensorData!.wsInstance = null;
      currSensorData!.isSubscribed = false;
    }
  }

  // ============================================================
  // ================ 3. WEBSOCKET MESSAGING ====================
  // ============================================================

  void _subscribe(int pondId) {
    Logger.debug(
      "[PondMonitoringLogic] - _subscribe",
      "Sending subscribe message for pondId: $pondId"
    );
    
    _sendWsMessage({
      "type": "subscribe",
      "payload": {"pond_id": pondId},
    });
    currSensorData?.isSubscribed = true;
  }

  void _unsubscribe(int pondId) {
    Logger.debug(
      "[PondMonitoringLogic] - _unsubscribe",
      "Sending unsubscribe message for pondId: $pondId"
    );
    
    _sendWsMessage({
      "type": "unsubscribe",
      "payload": {"pond_id": pondId},
    });
    currSensorData?.isSubscribed = false;
  }

  void _sendWsMessage(Map<String, dynamic> msg) {
    try {
      if (currSensorData?.wsInstance != null &&
          currSensorData!.wsInstance!.readyState == WebSocket.open) {
        final messageJson = json.encode(msg);
        Logger.debug(
          "[PondMonitoringLogic] - _sendWsMessage",
          "Sending message: $messageJson"
        );
        currSensorData!.wsInstance!.add(messageJson);
      } else {
        Logger.error(
          "[PondMonitoringLogic] - _sendWsMessage",
          "WebSocket not connected or readyState not open"
        );
      }
    } catch (e, stackTrace) {
      Logger.error(
        "[PondMonitoringLogic] - _sendWsMessage",
        "Failed to send message: $e\nStack: $stackTrace"
      );
    }
  }

  void _handleWsMessage(dynamic message) {
    Logger.debug(
      "[PondMonitoringLogic] - _handleWsMessage",
      "Processing message: $message"
    );
    
    try {
      final decoded = json.decode(message);
      final messageType = decoded["type"];

      Logger.debug(
        "[PondMonitoringLogic] - _handleWsMessage",
        "Message type: $messageType"
      );

      switch (messageType) {
        case "sensor_data":
          final payload = decoded["payload"];
          if (payload != null) {
            final rawData = payload["data"];
            if (rawData is String) {
              Logger.debug(
                "[PondMonitoringLogic] - _handleWsMessage",
                "Parsing raw string data"
              );
              currSensorData = PondMonitoringModel.fromRawData(rawData)
                ..wsInstance = currSensorData?.wsInstance
                ..isSubscribed = true;
            } else if (rawData is Map) {
              Logger.debug(
                "[PondMonitoringLogic] - _handleWsMessage",
                "Parsing map data, keys: ${rawData.keys}"
              );
              currSensorData = PondMonitoringModel.fromJson(
                  Map<String, dynamic>.from(rawData))
                ..wsInstance = currSensorData?.wsInstance
                ..isSubscribed = true;
            }
            Logger.info(
              "[PondMonitoringLogic] - _handleWsMessage",
              "Sensor data updated successfully"
            );
          }
          notifyListeners();
          break;

        case "subscribe_response":
          final payload = decoded["payload"];
          final status = payload?["status"];
          Logger.debug(
            "[PondMonitoringLogic] - _handleWsMessage",
            "Subscribe response status: $status"
          );
          
          if (status != "success") {
            final errorMessage =
                payload?["desc"] ?? "Gagal terhubung ke perangkat";
            Logger.error(
              "[PondMonitoringLogic] - _handleWsMessage",
              "Subscribe failed: $errorMessage"
            );
            
            if (context.mounted) {
              context.read<PopupInfoLogic>().show(
                    status: "error",
                    title: "Koneksi Gagal",
                    message: errorMessage,
                  );
            }
            _disconnectWs();
          } else {
            Logger.info(
              "[PondMonitoringLogic] - _handleWsMessage",
              "Subscribe successful for pondId: $currPondId"
            );
          }
          break;

        case "unsubscribe":
          final payload = decoded["payload"];
          final description = payload?["description"] ?? "Pond disconnected";
          Logger.info(
            "[PondMonitoringLogic] - _handleWsMessage",
            "Unsubscribe received: $description"
          );

          currSensorData = null;
          _isConnected = false;

          _wsSubscription?.cancel();
          _wsSubscription = null;

          if (context.mounted) {
            context.read<PopupInfoLogic>().show(
                  status: "warning",
                  title: "Terputus",
                  message: description,
                );
          }
          notifyListeners();
          break;

        default:
          Logger.debug(
            "[PondMonitoringLogic] - _handleWsMessage",
            "Unhandled WS type: $messageType"
          );
      }
    } catch (e, stackTrace) {
      Logger.error(
        "[PondMonitoringLogic] - _handleWsMessage",
        "Failed to parse message: $e\nStack: $stackTrace"
      );
    }
  }

  // ============================================================
  // ================ 4. UTILITY METHODS ========================
  // ============================================================

  void logCurrentState() {
    Logger.debug(
      "[PondMonitoringLogic] - logCurrentState",
      """
      Current State:
      - pondId: $currPondId
      - isConnected: $_isConnected
      - isDisposed: $_isDisposed
      - currSensorData: ${currSensorData != null ? 'exists' : 'null'}
      - sensorsThreshold: ${sensorsThreshold != null ? 'exists' : 'null'}
      - WS subscription: ${_wsSubscription != null ? 'active' : 'inactive'}
      - WebSocket readyState: ${currSensorData?.wsInstance?.readyState ?? 'no instance'}
      """
    );
  }
}