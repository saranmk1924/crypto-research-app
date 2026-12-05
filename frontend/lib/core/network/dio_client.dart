// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Wraps the single Dio HTTP client shared by all data sources
/// (registered once in GetIt).
class DioClient {
  DioClient()
    : dio = Dio(
        BaseOptions(
          // Every request path (e.g. '/coins') is appended to this URL.
          baseUrl: AppConfig.baseUrl,
          // Give up if the server can't be reached or answers too slowly.
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: {'Accept': 'application/json'},
        ),
      );

  final Dio dio;
}