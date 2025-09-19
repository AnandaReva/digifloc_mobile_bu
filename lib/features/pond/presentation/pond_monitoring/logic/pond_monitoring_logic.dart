import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:digifloc_mobile_service/core/utils/shared_preference.dart';
import 'package:digifloc_mobile_service/core/utils/utils.dart';
import 'package:digifloc_mobile_service/features/common/presentation/loading_spinner/logic/loading_spinner_logic.dart';
import 'package:digifloc_mobile_service/features/common/presentation/pop_up_info/logic/popup_info_logic.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_monitoring_model.dart';
import 'package:digifloc_mobile_service/features/pond/model/pond_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PondMonitoringLogic extends ChangeNotifier {
  PondMonitoringLogic(
    this.context, {
    required Map<String, dynamic> currPondData,
  }) : pond = PondModel.fromJson(currPondData);

  final BuildContext context;
  final PondModel pond;

  StreamSubscription? _wsSubscription;
  PondMonitoringModel? currSensorData;

  bool _isConnected = false;
  bool _isDisposed = false;

  bool get isConnected => _isConnected;
  int get currPondId => pond.id;

  // ============================================================
  // ===========  SENSOR CHECKING & COLOR LOGIC  ================
  // ============================================================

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
    if (val < min || val > max) return AppTheme.dangerColor;

    return Colors.black;
  }

  // ============================================================
  // ================ 1. INIT & LIFECYCLE =======================
  // ============================================================

  Future<void> init() async {
    Logger.debug("[PondMonitoringLogic] - init", "START - pondId: $currPondId");
    await connectPond();
    Logger.debug("[PondMonitoringLogic] - init", "END");
  }

  /// Connect ke WS & subscribe pond
  Future<void> connectPond() async {
    Logger.debug(
      "[PondMonitoringLogic] - connectPond",
      "START - pondId: $currPondId, isConnected: $_isConnected",
    );

    LoadingSpinnerLogic.show();

    try {
      final url = await getWsUrl();
      if (url == null) {
        _isConnected = false;
        notifyListeners();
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
          _isConnected = false;
          notifyListeners();
          _reconnectWithDelay();
        },
        onDone: () {
          _isConnected = false;
          notifyListeners();
          _reconnectWithDelay();
        },
      );

      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) _subscribe(currPondId);
      });
    } catch (e, stackTrace) {
      _isConnected = false;
      notifyListeners();
      Logger.error(
        "[PondMonitoringLogic] - connectPond",
        "WS connect error: $e\n$stackTrace",
      );
      _reconnectWithDelay();
    } finally {
      LoadingSpinnerLogic.hide();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      _unsubscribe(currPondId);
    } catch (_) {}
    _wsSubscription?.cancel();
    _wsSubscription = null;
    super.dispose();
  }

  // ============================================================
  // ============= 2. WEBSOCKET CONNECTION HANDLING =============
  // ============================================================

  Future<String?> getSessionId() async =>
      await SharedPreference.getLocalStorage("session_id");

  Future<String?> getWsUrl() async {
    Logger.debug("[PondMonitoringLogic] - getWsUrl", "Building WebSocket URL");

    final baseUrl = getBaseWsUrl();
    if (baseUrl == null || baseUrl.isEmpty) {
      Logger.error(
        "[PondMonitoringLogic] - getWsUrl",
        "Base WS URL is null or empty",
      );
      return null;
    }

    final sessionId = await getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      Logger.error(
        "[PondMonitoringLogic] - getWsUrl",
        "session_id is null or empty",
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
      "BASE_WS_URL from env: $baseUrl",
    );
    return baseUrl;
  }

  Future<void> _reconnectWithDelay() async {
    if (_isDisposed) return;
    await Future.delayed(const Duration(seconds: 3));
    if (!_isDisposed) await connectPond();
  }

  // ============================================================
  // ================ 3. WEBSOCKET MESSAGING ====================
  // ============================================================

  void _subscribe(int pondId) {
    _sendWsMessage({
      "type": "subscribe",
      "payload": {"pond_id": pondId},
    });
    currSensorData?.isSubscribed = true;
  }

  void _unsubscribe(int pondId) {
    _sendWsMessage({
      "type": "unsubscribe",
      "payload": {"pond_id": pondId},
    });
    currSensorData?.isSubscribed = false;
  }

  void _sendWsMessage(Map<String, dynamic> msg) {
    if (currSensorData?.wsInstance?.readyState == WebSocket.open) {
      currSensorData!.wsInstance!.add(json.encode(msg));
    }
  }

  void _handleWsMessage(dynamic message) {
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
        notifyListeners();
        break;
      case "subscribe_response":
        if (decoded["payload"]?["status"] != "success" && context.mounted) {
          context.read<PopupInfoLogic>().show(
            status: "error",
            title: "Koneksi Gagal",
            message:
                decoded["payload"]?["desc"] ?? "Gagal terhubung ke perangkat",
          );
          _isConnected = false;
          notifyListeners();
        }
        break;
      case "unsubscribe":
        currSensorData = null;
        _isConnected = false;
        _wsSubscription?.cancel();
        _wsSubscription = null;
        if (context.mounted) {
          context.read<PopupInfoLogic>().show(
            status: "warning",
            title: "Terputus",
            message: decoded["payload"]?["description"] ?? "Pond disconnected",
          );
        }
        notifyListeners();
        break;
    }
  }
}
