import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import 'environment.dart';

/// Base URL del Core (FastAPI). Configurable en runtime vía [configure].
abstract final class CoreApiConfig {
  static const productionBaseUrl = 'https://core-santander.onrender.com';

  static String _baseUrl = productionBaseUrl;

  static String get baseUrl => _baseUrl;

  static void initialize(Environment environment) {
    _baseUrl = switch (environment) {
      Environment.production => productionBaseUrl,
      // Debug apunta al Core en Render; para Core local ver comentario en main.dart
      Environment.development => productionBaseUrl,
    };
  }

  static void configure({required String baseUrl}) {
    _baseUrl = _normalizeBaseUrl(baseUrl);
  }

  /// URL del Core local (emulador Android / desktop). Usar con [configure].
  static String get localDevelopmentBaseUrl => _localBaseUrl();

  static String _localBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:8003';
    }

    if (Platform.isAndroid) {
      // Emulador Android: localhost del host es 10.0.2.2
      return 'http://10.0.2.2:8003';
    }

    return 'http://localhost:8003';
  }

  static String _normalizeBaseUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return productionBaseUrl;
    }

    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
