import 'package:dio/dio.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Talks to the same autoworkshop backend AutoshopPro uses, but only the
/// /consumer/* routes — a completely separate auth domain (ConsumerAuthGate)
/// from the workshop-tenant JWTs, so this client/token never overlaps with
/// AutoshopPro's.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ));
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.extra['auth'] != false) {
          final token = await TokenStorage.instance.read();
          if (token == null) {
            handler.reject(DioException(requestOptions: options, error: ApiException('Not signed in', statusCode: 401)));
            return;
          }
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          await TokenStorage.instance.clear();
          onForceLogout?.call();
        }
        handler.next(error);
      },
    ));
  }

  static final ApiClient instance = ApiClient._internal();
  static const baseUrl = 'https://api.avinertech.com/api/v1';

  late final Dio _dio;
  Dio get dio => _dio;

  void Function()? onForceLogout;

  ApiException _toApiException(DioException e) {
    if (e.error is ApiException) return e.error as ApiException;
    final data = e.response?.data;
    String msg;
    if (data is Map && (data['error'] != null || data['message'] != null)) {
      msg = (data['error'] ?? data['message']).toString();
    } else {
      msg = e.message ?? 'Network error';
    }
    return ApiException(msg, statusCode: e.response?.statusCode);
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query, bool auth = true, T Function(dynamic)? map}) async {
    try {
      final r = await _dio.get(path, queryParameters: query, options: Options(extra: {'auth': auth}));
      return map != null ? map(r.data) : r.data as T;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<T> post<T>(String path, {dynamic body, bool auth = true, T Function(dynamic)? map}) async {
    try {
      final r = await _dio.post(path, data: body, options: Options(extra: {'auth': auth}));
      return map != null ? map(r.data) : r.data as T;
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }
}
