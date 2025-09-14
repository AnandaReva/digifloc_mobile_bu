import 'dart:async';

import 'package:digifloc_mobile_service/core/config/app_theme.dart';
import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:flutter/material.dart';

class PondMonitoringLogic extends ChangeNotifier {
  PondMonitoringLogic(this.context, {this.sensorsThreshold});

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
          return AppTheme.warningColor;
        }
        if (val < minTh || val > maxTh) {
          return AppTheme.dangerColor;
        }
        break;

      case "ph":
        final minTh = sensorsThreshold?["ph_min_th"];
        final maxTh = sensorsThreshold?["ph_max_th"];
        if (minTh == null || maxTh == null) {
          return AppTheme.warningColor;
        }
        if (val < minTh || val > maxTh) {
          return AppTheme.dangerColor;
        }
        break;

      case "current":
        final minTh = sensorsThreshold?["current_min_th"];
        final maxTh = sensorsThreshold?["current_max_th"];
        if (minTh == null || maxTh == null) {
          return AppTheme.warningColor;
        }
        if (val < minTh || val > maxTh) {
          return AppTheme.dangerColor;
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
    
    Logger.debug("PondMonitoringLogic - init - sensorsThreshold: ", sensorsThreshold );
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
      if (AppTheme.ws != null) {
        await _wsSubscription?.cancel();
        try {
          AppTheme.ws!.close();
        } catch (_) {}
        AppTheme.ws = null;
      }

      Logger.debug("PondMonitoringLogic", "Make new WS conn...");
      AppTheme.ws = await WebSocket.connect(url);
      AppTheme.ws!.pingInterval = const Duration(seconds: 30);

      // Cancel subscription lama
      await _wsSubscription?.cancel();

      // Listen WebSocket global
      _wsSubscription = AppTheme.ws!.listen(
        (message) {
          if (_isDisposed) return;
          _isConnected = true;
          notifyListeners();
          Logger.debug("PondMonitoringLogic", "Received message: $message");
          _handleWsMessage(message);
        },
        onError: (err) {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.error("PondMonitoringLogic", "WS error: $err");
          _reconnectWithDelay();
        },
        onDone: () {
          if (_isDisposed) return;
          _isConnected = false;
          notifyListeners();
          Logger.debug("PondMonitoringLogic", "WS closed");
          _reconnectWithDelay();
        },
      );

      // Subscribe setelah WS siap
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!_isDisposed) {
          _subscribe(AppTheme.currPondId);
        }
      });
    } catch (e) {
      if (_isDisposed) return;
      _isConnected = false;
      notifyListeners();
      Logger.error("PondMonitoringLogic", "WS connect error: $e");
      _reconnectWithDelay();
    } finally {
      LoadingSpinnerLogic.hide();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      _unsubscribe(AppTheme.currPondId);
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
      Logger.error("PondMonitoringLogic", "Failed to get session_id: $e");
      return null;
    }
  }

  Future<String?> getWsUrl() async {
    final baseUrl = getBaseWsUrl();
    if (baseUrl == null || baseUrl.isEmpty) return null;

    final sessionId = await getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      Logger.error("PondMonitoringLogic", "session_id is null or empty");
      return null;
    }

    final url = "${baseUrl}user-connect?session_id=$sessionId";
    Logger.debug("PondMonitoringLogic", "WS URL: $url");
    return url;
  }

  static String? getBaseWsUrl() {
    return Utils.getEnv("BASE_WS_URL", required: true);
  }

  Future<void> _reconnectWithDelay() async {
    if (_isDisposed) return;
    Logger.debug("PondMonitoringLogic", "Reconnect...");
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
      if (AppTheme.ws != null && AppTheme.ws!.readyState == WebSocket.open) {
        AppTheme.ws!.add(json.encode(msg));
      } else {
        Logger.error("PondMonitoringLogic", "WS belum terhubung!");
      }
    } catch (e) {
      Logger.error("PondMonitoringLogic", "Failed to send message: $e");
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
            "PondMonitoringLogic",
            "Unsubscribe received: $description",
          );

          // --- Step 1: Update status & sensor ---
          currSensorData = {}; // Kosongkan sensor
          _isConnected = false;

          // --- Step 2: Cancel subscription & WS instance ---
          _wsSubscription?.cancel();
          _wsSubscription = null;
          AppTheme.ws = null;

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
            "PondMonitoringLogic",
            "Unhandled WS type: ${decoded["type"]}",
          );
      }
    } catch (e) {
      Logger.error("PondMonitoringLogic", "Failed to parse message: $e");
    }
  }
}
