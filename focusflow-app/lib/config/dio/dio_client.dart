import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class DioClient {
  DioClient._();

  static Dio createDio({String? baseUrl}) {
    final resolvedUrl = baseUrl ?? AppConstants.resolveApiBaseUrl();
    final dio = Dio(
      BaseOptions(
        baseUrl: resolvedUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    return dio;
  }
}
