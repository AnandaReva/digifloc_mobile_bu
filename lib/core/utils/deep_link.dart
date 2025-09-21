import 'package:digifloc_mobile_service/core/utils/logger.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

typedef DeepLinkHandler = void Function(Uri uri, GoRouter router);

class DeepLink {
  final className = "[DeepLink]";

  final Map<String, DeepLinkHandler> _handlers = {};

  /// Daftar handler untuk host tertentu
  void registerHandler(String host, DeepLinkHandler handler) {
    _handlers[host] = handler;
  }

  /// Jalankan handler sesuai host
  void handleIncomingUri(Uri? uri, GoRouter router) {
    if (uri == null) return;

    if (uri.scheme != 'digifloc') {
      Logger.warning(
        "$className - handleIncomingUri",
        "❌ Unsupported scheme: ${uri.scheme}",
      );
      return;
    }

    final handler = _handlers[uri.host];
    if (handler != null) {
      handler(uri, router);
    } else {
      Logger.warning(
        "$className - handleIncomingUri",
        "⚠️ No handler registered for host=${uri.host}",
      );
    }
  }

  /// Setup semua handler deep link
  void setupHandlers() {
    registerHandler("reset-password-verify", (uri, router) {
      final token = uri.queryParameters['token'];
      if (token != null && token.isNotEmpty) {
        Logger.info("$className reset-password-verify", "Token=$token");
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Gunakan path relatif, jangan sertakan "digifloc://"
          router.go(
            Uri(
              path: '/reset-password-verify',
              queryParameters: {'token': token},
            ).toString(),
            extra: true, // <-- dari deep link
          );
        });
      }
    });

    registerHandler("open-pond", (uri, router) {
      final pondId = uri.queryParameters['id'];
      if (pondId != null) {
        Logger.info("$className open-pond", "Navigate to pond=$pondId");
        router.go('/pond-detail/$pondId');
      }
    });

    // Tambahkan handler lain di sini tanpa mengubah main.dart
  }
}
