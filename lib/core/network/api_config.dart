import 'dart:io';

import 'package:flutter/foundation.dart';

/// Connection settings for the StyliQ AI service (the FastAPI backend in
/// `backend/`). Override at build/run time instead of editing code:
///
///   flutter run --dart-define=STYLIQ_API_URL=http://192.168.1.20:8000
///   flutter build apk --dart-define=STYLIQ_API_URL=https://api.example.com \
///       --dart-define=STYLIQ_API_KEY=`<shared secret>`
///
/// Defaults:
///  * Android emulator reaches the host machine at 10.0.2.2.
///  * iOS simulator / desktop: use http://localhost:8000.
///  * A real phone needs the computer's LAN IP or a deployed HTTPS URL.
///
/// NEVER put the Gemini key here: it lives only on the backend.
class ApiConfig {
  const ApiConfig._();

  static const bool _hasCustomUrl = bool.hasEnvironment('STYLIQ_API_URL');

  static const String baseUrl = String.fromEnvironment(
    'STYLIQ_API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Platform-appropriate base URL when `STYLIQ_API_URL` is not overridden.
  static String get resolvedBaseUrl {
    if (_hasCustomUrl) return baseUrl;
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8000';
    return 'http://localhost:8000';
  }

  /// Optional shared secret, sent as `X-API-Key` (see APP_TOKEN in backend/.env).
  static const String apiKey = String.fromEnvironment('STYLIQ_API_KEY');

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Gemini can take a while on a cold request, so be generous.
  static const Duration receiveTimeout = Duration(seconds: 60);
}
