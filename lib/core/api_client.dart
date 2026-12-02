import 'package:dio/dio.dart';

/// The ONE Dio client of the whole app.
/// Base URL, timeouts and headers live here and nowhere else.
class ApiClient {
  ApiClient._();

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://kitsu.app/api/edge',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/vnd.api+json'},
    ),
  );
}
