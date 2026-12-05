// lib/core/config/app_config.dart

/// App-wide configuration constants.
class AppConfig {
  // Private constructor: this class is only a holder of constants and
  // should never be instantiated.
  AppConfig._();

  // Switch `baseUrl` below depending on where the backend runs:
  //   Android emulator -> http://10.0.2.2:8787
  //   iOS simulator    -> http://localhost:8787
  //   Deployed Worker  -> https://crypto-research-api.saran-dev-apps.workers.dev

  /// Backend (Cloudflare Worker) URL, with no trailing slash.
  /// Used by DioClient as the base URL for every request.
  static const String baseUrl =
      'https://crypto-research-api.saran-dev-apps.workers.dev';
}