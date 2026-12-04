import 'dart:io';

import 'package:flutter/foundation.dart';

class ApiConstants {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.trim().isNotEmpty) {
      return _configuredBaseUrl.trim();
    }

    if (kReleaseMode) {
      throw StateError(
        'API_BASE_URL must be provided when building a release app.',
      );
    }

    if (kIsWeb) return 'http://localhost:8080';
    if (Platform.isAndroid) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }

  static const String recommendations = '/recommendations';
  static const String checks = '/checks';
}
