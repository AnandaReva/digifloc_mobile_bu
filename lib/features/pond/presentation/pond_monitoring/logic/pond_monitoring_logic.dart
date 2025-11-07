import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_confirm/logic/popup_confirm_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_monitoring_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondMonitoringLogic with ChangeNotifier {
  final className = "[PondMonitoringLogic]";

  // ================= State =================

  PondMonitoringModel? currSensorData;

  final Map<String, dynamic> currPondData;

  bool _isInitialized = false;

  bool isConnected = false;
  bool isDispossed = false;
  bool _isManualReconnect = false;

  StreamSubscription? _wsSubscription;
  BuildContext? _currentContext;
  Timer? _reconnectTimer;

  PondMonitoringLogic({required this.currPondData});

  // ================= Getters =================
  bool isFirstTimeConnecting = true;

  // ================ Helper =================
  void safeNotifyListeners() {
    if (isDispossed) {
      Logger.debug(
        "$className - safeNotifyListeners",
        "Instance disposed, skipping notifyListeners",
      );
      return;
    }
    try {
      notifyListeners();
      Logger.debug(
        "$className - safeNotifyListeners",
        "Listeners notified successfully",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className - safeNotifyListeners",
        "Error notifying listeners: $e\nStackTrace: $stackTrace",
      );
    }
  }

  void showPopup({
    required String status,
    required String title,
    required String message,
  }) {
    Logger.debug(
      "$className - showPopup",
      "Called with status: $status, title: $title",
    );

    if (_currentContext == null) {
      Logger.warning(
        "$className - showPopup",
        "Context is null, cannot show popup",
      );
      return;
    }

    try {
      _currentContext!.read<PopupInfoLogic>().show(
        status: status,
        title: title,
        message: message,
      );
      Logger.info("$className - showPopup", "Popup shown successfully");
    } catch (e, stackTrace) {
      Logger.error(
        "$className - showPopup",
        "Error showing popup: $e\nStackTrace: $stackTrace",
      );
    }
  }

  void showConfirm({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String confirmText = "Ya",
    VoidCallback? onCancel,
  }) {
    Logger.debug(
      "$className - showConfirm",
      "Called with title: $title, confirmText: $confirmText",
    );

    if (_currentContext == null) {
      Logger.warning(
        "$className - showConfirm",
        "Context is null, cannot show confirm dialog",
      );
      return;
    }

    try {
      _currentContext!.read<PopupConfirmLogic>().show(
        title: title,
        message: message,
        onConfirm: onConfirm,
        confirmText: confirmText,
        onCancel: onCancel,
      );
      Logger.info(
        "$className - showConfirm",
        "Confirm dialog shown successfully",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className - showConfirm",
        "Error showing confirm dialog: $e\nStackTrace: $stackTrace",
      );
    }
  }

  void showLoading() {
    Logger.debug("$className - showLoading", "Showing loading spinner");
    LoadingSpinnerLogic.show();
    Logger.info("$className - showLoading", "Loading spinner shown");
  }

  void hideLoading() {
    Logger.debug("$className - hideLoading", "Hiding loading spinner");
    LoadingSpinnerLogic.hide();
    Logger.info("$className - hideLoading", "Loading spinner hidden");
  }

  void _setConnected(bool connected) {
    Logger.debug(
      "$className - _setConnected",
      "Changing isConnected from $isConnected to $connected",
    );
    isConnected = connected;
    Logger.debug(
      "$className - _setConnected",
      "STATE CHANGE - isConnected=$isConnected",
    );
    safeNotifyListeners();
  }

  // ============================================================
  // ================ 1. INIT & LIFECYCLE =======================
  // ============================================================
  Future<void> init(BuildContext context) async {
    if (_isInitialized) {
      Logger.info("$className - init", "Sudah diinisialisasi, skip");
      return;
    }

    _isInitialized = true;

    Logger.debug(
      "$className - init",
      "START - context: $context, pond ID: ${currPondData["id"]}",
    );

    _currentContext = context;
    Logger.debug("$className - init", "Context set successfully");

    await connectPond();
    _startReconnectTimer();
    Logger.debug("$className - init", "END");
  }

  Future<void> connectPond() async {
    Logger.debug(
      "$className - connectPond",
      "START - pond ID: ${currPondData["id"]}",
    );
    if (_isManualReconnect || isFirstTimeConnecting) {
      showLoading();
    }

    try {
      final url = await getWsUrl();
      Logger.debug("$className - connectPond", "WebSocket URL: $url");

      if (url == null) {
        Logger.error("$className - connectPond", "WebSocket URL is null");
        _setConnected(false);
        return;
      }

      // Tutup koneksi lama
      if (currSensorData?.wsInstance != null) {
        Logger.debug(
          "$className - connectPond",
          "Closing existing WebSocket connection",
        );
        await _wsSubscription?.cancel();
        currSensorData!.wsInstance?.close();
        currSensorData!.wsInstance = null;
        Logger.debug(
          "$className - connectPond",
          "Existing WebSocket connection closed",
        );
      }

      currSensorData ??= PondMonitoringModel();
      Logger.debug(
        "$className - connectPond",
        "Creating new WebSocket connection",
      );

      currSensorData!.wsInstance = await WebSocket.connect(url);
      currSensorData!.wsInstance!.pingInterval = const Duration(seconds: 30);
      Logger.debug(
        "$className - connectPond",
        "WebSocket connection established",
      );

      await _wsSubscription?.cancel();
      Logger.debug(
        "$className - connectPond",
        "Creating WebSocket subscription",
      );

        _wsSubscription = currSensorData!.wsInstance!.listen(
        _handleWsMessage,
        onError: (err) {
          Logger.error("$className - connectPond", "WebSocket onError: $err");
          _setConnected(false);
        },
        onDone: () {
          Logger.debug("$className - connectPond", "WebSocket onDone");
          _setConnected(false);
        },
      );

      Logger.debug(
        "$className - connectPond",
        "Scheduling subscribe after delay",
      );
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!isDispossed) {
          Logger.debug(
            "$className - connectPond",
            "Executing delayed subscribe",
          );
          _subscribe(currPondData["id"]);
        } else {
          Logger.debug(
            "$className - connectPond",
            "Instance disposed, skipping delayed subscribe",
          );
        }
      });

      Logger.info(
        "$className - connectPond",
        "CONNECT SUCCESS - pond ID: ${currPondData["id"]}",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className - connectPond",
        "CONNECT ERROR: $e\n$stackTrace",
      );
      _setConnected(false);
    } finally {
      hideLoading();
      Logger.debug("$className - connectPond", "END");
    }
  }

  @override
  void dispose() {
    Logger.debug("$className - dispose", "START");

    isDispossed = true;
    Logger.debug(
      "$className - dispose",
      "STATE CHANGE - isDisposed=$isDispossed",
    );

    try {
      Logger.debug(
        "$className - dispose",
        "Unsubscribing from pond ID: ${currPondData["id"]}",
      );
      _unsubscribe(currPondData["id"]);
    } catch (e, stackTrace) {
      Logger.error(
        "$className - dispose",
        "Error during unsubscribe: $e\n$stackTrace",
      );
    }

    Logger.debug("$className - dispose", "Cancelling WebSocket subscription");
    _wsSubscription?.cancel();
    _wsSubscription = null;

    Logger.debug("$className - dispose", "Closing WebSocket connection");
    currSensorData?.wsInstance?.close();
    currSensorData = null;

    Logger.debug("$className - dispose", "Cancelling reconnect timer");
    _reconnectTimer?.cancel();

    Logger.debug("$className - dispose", "Clearing context");
    _currentContext = null;

    super.dispose();
    Logger.debug("$className - dispose", "END - Instance disposed");
  }

  // ============================================================
  // ================ 2. WEBSOCKET HANDLING ====================
  // ============================================================
  Future<String?> getSessionId() async {
    Logger.debug(
      "$className - getSessionId",
      "Getting session_id from SharedPreferences",
    );
    final sessionId = await SharedPreference.getLocalStorage("session_id");
    Logger.debug(
      "$className - getSessionId",
      "Session ID: ${sessionId ?? 'null'}",
    );
    return sessionId;
  }

  Future<String?> getWsUrl() async {
    Logger.debug("$className - getWsUrl", "START");

    final baseUrl = Utils.getEnv("BASE_WS_URL", required: true);
    Logger.debug("$className - getWsUrl", "BASE_WS_URL: $baseUrl");

    if (baseUrl == null || baseUrl.isEmpty) {
      Logger.error("$className - getWsUrl", "BASE_WS_URL is null or empty");
      showPopup(
        status: "error",
        title: "Terjadi kesalahan",
        message: "Terjadi kesalahan pada konfigurasi aplikasi",
      );
      return null;
    }

    final sessionId = await getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      Logger.error("$className - getWsUrl", "Session ID is null or empty");
      showPopup(
        status: "error",
        title: "Koneksi Gagal",
        message: "Sesi tidak valid, silakan login kembali",
      );
      return null;
    }

    final url = "$baseUrl/user-connect?session_id=$sessionId";
    Logger.debug("$className - getWsUrl", "WebSocket URL: $url");
    Logger.debug("$className - getWsUrl", "END");

    return url;
  }

  void _startReconnectTimer() {
    Logger.debug("$className - _startReconnectTimer", "START");
    _reconnectTimer?.cancel(); // Cancel any existing timer
    _reconnectTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!isConnected && !isDispossed) {
        Logger.debug(
          "$className - Timer Tick",
          "Not connected, attempting to reconnect...",
        );
        connectPond();
      } else {
        Logger.debug(
          "$className - Timer Tick",
          "Already connected or instance disposed, skipping reconnect.",
        );
      }
    });
    Logger.debug("$className - _startReconnectTimer", "Timer started");
  }

  void _subscribe(int pondId) {
    Logger.debug("$className - _subscribe", "START - pond ID: $pondId");

    final message = {
      "type": "subscribe",
      "payload": {"pond_id": pondId},
    };

    Logger.debug(
      "$className - _subscribe",
      "Sending subscribe message: ${json.encode(message)}",
    );
    _sendWsMessage(message);

    currSensorData?.isSubscribed = true;
    Logger.debug(
      "$className - _subscribe",
      "STATE CHANGE - isSubscribed=${currSensorData?.isSubscribed}",
    );

    Logger.debug("$className - _subscribe", "END");
  }

  void _unsubscribe(int pondId) {
    Logger.debug("$className - _unsubscribe", "START - pond ID: $pondId");

    final message = {
      "type": "unsubscribe",
      "payload": {"pond_id": pondId},
    };

    Logger.debug(
      "$className - _unsubscribe",
      "Sending unsubscribe message: ${json.encode(message)}",
    );
    _sendWsMessage(message);

    currSensorData?.isSubscribed = false;
    Logger.debug(
      "$className - _unsubscribe",
      "STATE CHANGE - isSubscribed=${currSensorData?.isSubscribed}",
    );

    Logger.debug("$className - _unsubscribe", "END");
  }

  void _sendWsMessage(Map<String, dynamic> msg) {
    Logger.debug(
      "$className - _sendWsMessage",
      "START - message: ${json.encode(msg)}",
    );

    if (currSensorData?.wsInstance?.readyState == WebSocket.open) {
      Logger.debug(
        "$className - _sendWsMessage",
        "WebSocket is open, sending message",
      );
      currSensorData!.wsInstance!.add(json.encode(msg));
      Logger.info("$className - _sendWsMessage", "Message sent successfully");
    } else {
      Logger.warning(
        "$className - _sendWsMessage",
        "WebSocket is not open, readyState: ${currSensorData?.wsInstance?.readyState}",
      );
    }

    Logger.debug("$className - _sendWsMessage", "END");
  }

  void _handleWsMessage(dynamic message) {
    Logger.debug(
      "$className - _handleWsMessage",
      "START - raw message: $message",
    );

    try {
      final decoded = json.decode(message);
      Logger.debug(
        "$className - _handleWsMessage",
        "Decoded message type: ${decoded["type"]}",
      );

      switch (decoded["type"]) {
        case "sensor_data":
          Logger.debug(
            "$className - _handleWsMessage",
            "Processing sensor_data message",
          );

          final rawData = decoded["payload"]["data"];
          Logger.debug(
            "$className - _handleWsMessage",
            "Raw data type: ${rawData.runtimeType}",
          );

          if (rawData is String) {
            Logger.debug(
              "$className - _handleWsMessage",
              "Parsing raw data string",
            );
            currSensorData = PondMonitoringModel.fromRawData(rawData)
              ..wsInstance = currSensorData?.wsInstance
              ..isSubscribed = true;
          } else if (rawData is Map) {
            Logger.debug(
              "$className - _handleWsMessage",
              "Parsing raw data map",
            );
            currSensorData =
                PondMonitoringModel.fromJson(Map<String, dynamic>.from(rawData))
                  ..wsInstance = currSensorData?.wsInstance
                  ..isSubscribed = true;
          }

          Logger.debug(
            "$className - _handleWsMessage",
            "Sensor data updated successfully",
          );
          _setConnected(true);
          break;

        case "subscribe_response":
          Logger.debug(
            "$className - _handleWsMessage",
            "Processing subscribe_response message",
          );

          if (decoded["payload"]?["status"] != "success") {
            Logger.error(
              "$className - _handleWsMessage",
              "Subscribe failed: ${decoded["payload"]?["desc"]}",
            );

            if (isFirstTimeConnecting || _isManualReconnect) {
              // showPopup(
              //   status: "error",
              //   title: "Gagal Terhubung Ke Perangkat Kolam",
              //   message: "Periksa koneksi perangkat kolam Anda.",
              // );
              _isManualReconnect = false; 
            }
            
            if(isFirstTimeConnecting) {
              isFirstTimeConnecting = false;
            }

            _setConnected(false);
          } else {
            Logger.info(
              "$className - _handleWsMessage",
              "Subscribe successful",
            );
            _setConnected(true);
          }
          break;

        case "unsubscribe":
          Logger.debug(
            "$className - _handleWsMessage",
            "Processing unsubscribe message",
          );

          currSensorData = null;
          Logger.debug(
            "$className - _handleWsMessage",
            "STATE CHANGE - currSensorData set to null",
          );

          _setConnected(false);

          _wsSubscription?.cancel();
          _wsSubscription = null;
          Logger.debug(
            "$className - _handleWsMessage",
            "WebSocket subscription cancelled",
          );

          showPopup(
            status: "warning",
            title: "Terputus",
            message: decoded["payload"]?["description"] ?? "Pond disconnected",
          );
          break;

        default:
          Logger.debug(
            "$className - _handleWsMessage",
            "Unknown message type: ${decoded["type"]}",
          );
      }

      safeNotifyListeners();
      Logger.debug(
        "$className - _handleWsMessage",
        "Listeners notified after message processing",
      );
    } catch (e, stackTrace) {
      Logger.error(
        "$className - _handleWsMessage",
        "Error processing WebSocket message: $e\n$stackTrace",
      );
    }

    Logger.debug("$className - _handleWsMessage", "END");
  }

  // ================= Public Methods =================
  Future<void> reconnect() async {
    Logger.debug(
      "$className - reconnect",
      "START - Manual reconnection requested",
    );
    _isManualReconnect = true;
    await connectPond();
    Logger.debug("$className - reconnect", "END");
  }

  void refresh() {
    Logger.debug("$className - refresh", "START - Manual refresh requested");
    safeNotifyListeners();
    Logger.debug("$className - refresh", "END");
  }

  Future<void> resetSensorData() async {
    Logger.debug("$className - resetSensorData", "START");

    showConfirm(
      title: "Konfirmasi Reset Sensor",
      message: "Apakah Anda yakin ingin mereset data sensor sekarang?",
      confirmText: "Ya",
      onConfirm: () {
        Logger.debug("$className - resetSensorData", "User confirmed reset");

        currSensorData = null;
        Logger.debug(
          "$className - resetSensorData",
          "STATE CHANGE - currSensorData set to null",
        );

        safeNotifyListeners();
        Logger.debug(
          "$className - resetSensorData",
          "Listeners notified after reset",
        );

        showPopup(
          status: "success",
          title: "Berhasil",
          message: "Data sensor berhasil direset",
        );
      },
      onCancel: () {
        Logger.debug("$className - resetSensorData", "User cancelled reset");
      },
    );

    Logger.debug("$className - resetSensorData", "END");
  }

  Color getSensorTextColor(String key) {
    Logger.debug("$className - getSensorTextColor", "START - key: $key");

    if (currSensorData == null) {
      Logger.debug(
        "$className - getSensorTextColor",
        "currSensorData is null, returning grey",
      );
      return Colors.grey;
    }

    double? val;
    double min = 0, max = 0;

    switch (key) {
      case "temperature":
        val = currSensorData!.temperature;
        min = currPondData["temperature_min_th"] ?? 0.0;
        max = currPondData["temperature_max_th"] ?? 0.0;
        Logger.debug(
          "$className - getSensorTextColor",
          "Temperature: $val, min: $min, max: $max",
        );
        break;
      case "ph":
        val = currSensorData!.ph;
        min = currPondData["ph_min_th"] ?? 0.0;
        max = currPondData["ph_max_th"] ?? 0.0;
        Logger.debug(
          "$className - getSensorTextColor",
          "pH: $val, min: $min, max: $max",
        );
        break;
      case "current":
        val = currSensorData!.current;
        min = currPondData["curr_min_th"] ?? 0.0;
        max = currPondData["curr_max_th"] ?? 0.0;
        Logger.debug(
          "$className - getSensorTextColor",
          "Current: $val, min: $min, max: $max",
        );
        break;
      case "dissolvedOxygen":
        val = currSensorData!.dissolvedOxygen;
        min = currPondData["do_min_th"] ?? 0.0;
        max = currPondData["do_max_th"] ?? 0.0;
        Logger.debug(
          "$className - getSensorTextColor",
          "Dissolved Oxygen: $val, min: $min, max: $max",
        );
        break;
      default:
        Logger.debug(
          "$className - getSensorTextColor",
          "Unknown key: $key, returning black",
        );
        return Colors.black;
    }

    if (val == null) {
      Logger.debug(
        "$className - getSensorTextColor",
        "Value is null, returning grey",
      );
      return Colors.grey;
    }

    if (val < min || val > max) {
      Logger.debug(
        "$className - getSensorTextColor",
        "Value $val outside range [$min, $max], returning red",
      );
      return Colors.red;
    }

    Logger.debug(
      "$className - getSensorTextColor",
      "Value $val within range [$min, $max], returning black",
    );
    return Colors.black;
  }
}
