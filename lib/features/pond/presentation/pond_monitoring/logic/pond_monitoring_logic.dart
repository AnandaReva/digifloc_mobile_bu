import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_monitoring_model.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:flutter/material.dart';

class PondMonitoringLogic with ChangeNotifier {
  // ================= State =================
  PondModel pond;

  bool _isConnected = false;
  bool _isDisposed = false;
  bool _isLoading = false;

  StreamSubscription? _wsSubscription;
  PondMonitoringModel? currSensorData;

  // ================= Callbacks =================
  final VoidCallback onShowLoading;
  final VoidCallback onHideLoading;
  final void Function(String status, String title, String message)
  onShowPopupInfo;
  final VoidCallback onReconnectRequired;
  final Future<bool> Function(String title, String message) onShowConfirmPopup;

  PondMonitoringLogic({
    required this.pond,
    required this.onShowLoading,
    required this.onHideLoading,
    required this.onShowPopupInfo,
    required this.onReconnectRequired,
    required this.onShowConfirmPopup, required Map currPondData,
  });

  // ================= Getters =================
  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;
  int get currPondId => pond.id;
  PondMonitoringModel? get sensorData => currSensorData;

  // ================ Helper =================
  void _log(String message) {
    Logger.debug("[PondMonitoringLogic] - pondId: $currPondId", message);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    _log("STATE CHANGE - isLoading=$_isLoading");
    if (loading) {
      onShowLoading();
    } else {
      onHideLoading();
    }
    notifyListeners();
  }

  void _setConnected(bool connected) {
    _isConnected = connected;
    _log("STATE CHANGE - isConnected=$_isConnected");
    notifyListeners();
  }

  void _showPopup(String status, String title, String message) {
    _log("Popup [$status] - $title: $message");
    onShowPopupInfo(status, title, message);
  }

  // ============================================================
  // ================ 1. INIT & LIFECYCLE =======================
  // ============================================================
  Future<void> init() async {
    _log("INIT START");
    await connectPond();
    _log("INIT END");
  }

  Future<void> connectPond() async {
    _log("CONNECT START");
    _setLoading(true);

    try {
      final url = await getWsUrl();
      if (url == null) {
        _setConnected(false);
        return;
      }

      // Tutup WS lama
      if (currSensorData?.wsInstance != null) {
        await _wsSubscription?.cancel();
        currSensorData!.wsInstance?.close();
        currSensorData!.wsInstance = null;
      }

      currSensorData ??= PondMonitoringModel();
      currSensorData!.wsInstance = await WebSocket.connect(url);
      currSensorData!.wsInstance!.pingInterval = const Duration(seconds: 30);

      await _wsSubscription?.cancel();
      _wsSubscription = currSensorData!.wsInstance!.listen(
        _handleWsMessage,
        onError: (err) {
          _log("WS ERROR: $err");
          _setConnected(false);
          _reconnectWithDelay();
        },
        onDone: () {
          _log("WS DONE");
          _setConnected(false);
          _reconnectWithDelay();
        },
      );

      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) _subscribe(currPondId);
      });

      _log("CONNECT SUCCESS");
    } catch (e, stackTrace) {
      _log("CONNECT ERROR: $e\n$stackTrace");
      _setConnected(false);
      _reconnectWithDelay();
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _log("DISPOSE");
    try {
      _unsubscribe(currPondId);
    } catch (_) {}
    _wsSubscription?.cancel();
    _wsSubscription = null;
    super.dispose();
  }

  // ============================================================
  // ================ 2. WEBSOCKET HANDLING ====================
  // ============================================================
  Future<String?> getSessionId() async =>
      await SharedPreference.getLocalStorage("session_id");

  Future<String?> getWsUrl() async {
    _log("Building WS URL");
    final baseUrl = Utils.getEnv("BASE_WS_URL", required: true);
    if (baseUrl == null || baseUrl.isEmpty) {
      _showPopup("error", "Koneksi Gagal", "URL WebSocket tidak valid");
      return null;
    }

    final sessionId = await getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      _showPopup(
        "error",
        "Koneksi Gagal",
        "Sesi tidak valid, silakan login kembali",
      );
      onReconnectRequired();
      return null;
    }

    final url = "${baseUrl}user-connect?session_id=$sessionId";
    _log("Final WS URL: $url");
    return url;
  }

  Future<void> _reconnectWithDelay() async {
    if (_isDisposed) return;
    _log("RECONNECT WITH DELAY");
    await Future.delayed(const Duration(seconds: 3));
    if (!_isDisposed) await connectPond();
  }

  void _subscribe(int pondId) {
    _sendWsMessage({
      "type": "subscribe",
      "payload": {"pond_id": pondId},
    });
    currSensorData?.isSubscribed = true;
    _log("Subscribed to pond $pondId");
  }

  void _unsubscribe(int pondId) {
    _sendWsMessage({
      "type": "unsubscribe",
      "payload": {"pond_id": pondId},
    });
    currSensorData?.isSubscribed = false;
    _log("Unsubscribed from pond $pondId");
  }

  void _sendWsMessage(Map<String, dynamic> msg) {
    if (currSensorData?.wsInstance?.readyState == WebSocket.open) {
      currSensorData!.wsInstance!.add(json.encode(msg));
      _log("Sent WS message: ${json.encode(msg)}");
    }
  }

  void _handleWsMessage(dynamic message) async {
    _log("WS message received: $message");
    try {
      final decoded = json.decode(message);
      switch (decoded["type"]) {
        case "sensor_data":
          final rawData = decoded["payload"]["data"];
          if (rawData is String) {
            currSensorData = PondMonitoringModel.fromRawData(rawData)
              ..wsInstance = currSensorData?.wsInstance
              ..isSubscribed = true;
          } else if (rawData is Map) {
            currSensorData =
                PondMonitoringModel.fromJson(Map<String, dynamic>.from(rawData))
                  ..wsInstance = currSensorData?.wsInstance
                  ..isSubscribed = true;
          }
          _setConnected(true);
          notifyListeners();
          break;
        case "subscribe_response":
          if (decoded["payload"]?["status"] != "success") {
            _showPopup(
              "error",
              "Koneksi Gagal",
              decoded["payload"]?["desc"] ?? "Gagal terhubung ke perangkat",
            );
            _setConnected(false);
          } else {
            _setConnected(true);
          }
          break;
        case "unsubscribe":
          currSensorData = null;
          _setConnected(false);
          _wsSubscription?.cancel();
          _wsSubscription = null;
          _showPopup(
            "warning",
            "Terputus",
            decoded["payload"]?["description"] ?? "Pond disconnected",
          );
          break;
      }
    } catch (e, stackTrace) {
      _log("WS HANDLER ERROR: $e\n$stackTrace");
    }
  }

  Color getSensorTextColor(String key) {
    Logger.debug(
      "[PondMonitoringLogic] - getSensorTextColor",
      "Checking color for $key, currSensorData: ${currSensorData != null}",
    );

    if (currSensorData == null) return Colors.grey;

    double? val;
    double min = 0, max = 0;

    switch (key) {
      case "temperature":
        val = currSensorData!.temperature;
        min = pond.temperatureMinTh;
        max = pond.temperatureMaxTh;
        break;
      case "ph":
        val = currSensorData!.ph;
        min = pond.phMinTh;
        max = pond.phMaxTh;
        break;
      case "current":
        val = currSensorData!.current;
        min = pond.currentMinTh;
        max = pond.currentMaxTh;
        break;
      default:
        Logger.warning(
          "[PondMonitoringLogic] - getSensorTextColor",
          "Unknown key: $key",
        );
        return Colors.black;
    }

    if (val == null) return Colors.grey;
    if (val < min || val > max) return Colors.red;

    return Colors.black;
  }

  // ================= Public Methods =================
  Future<void> reconnect() async {
    _log("Manual reconnection requested");
    await connectPond();
  }

  void refresh() {
    _log("Refresh requested");
    notifyListeners();
  }

  // 🔹 Example method to trigger confirm popup
  Future<void> resetSensorData() async {
    _log("Reset sensor data requested");
    final confirmed = await onShowConfirmPopup(
      "Konfirmasi Reset Sensor",
      "Apakah Anda yakin ingin mereset data sensor sekarang?",
    );
    if (confirmed) {
      currSensorData = null;
      notifyListeners();
      _showPopup("success", "Berhasil", "Data sensor berhasil direset");
    }
  }
}
