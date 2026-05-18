import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

import '../../routes/app_routes.dart';
import '../../utils/constants.dart';

class ApiProvider {
  late final Dio _dio;
  final _storage = GetStorage();

  ApiProvider() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add auth token if exists
          final token = _storage.read<String>(StorageKeys.accessToken);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) {
          // Handle 401 → logout
          if (error.response?.statusCode == 401) {
            _handleUnauthorized();
          }
          handler.next(error);
        },
      ),
    );

    // Log requests in debug mode
    _dio.interceptors.add(
      LogInterceptor(
        request: false,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );
  }

  void _handleUnauthorized() {
    _storage.remove(StorageKeys.accessToken);
    _storage.remove(StorageKeys.adminData);
    _storage.write(StorageKeys.isLoggedIn, false);
    Get.offAllNamed(AppRoutes.login);
  }

  // ─────────────────────────────────────────────────────────
  // Generic HTTP methods
  // ─────────────────────────────────────────────────────────

  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await _dio.post(path,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> patch(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      return await _dio.patch(path,
          data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(
      String path, {
        dynamic data,
      }) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ─────────────────────────────────────────────────────────
  // Multipart upload
  // ─────────────────────────────────────────────────────────

  Future<Response> uploadFile(
      String path, {
        required String filePath,
        required String fieldName,
        Map<String, dynamic>? extraData,
        Map<String, dynamic>? queryParameters,
      }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?extraData,
      });
      return await _dio.post(
        path,
        data: formData,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ─────────────────────────────────────────────────────────
  // Error handling
  // ─────────────────────────────────────────────────────────

  ApiException _handleError(DioException error) {
    String message = 'حدث خطأ غير متوقع';
    int? statusCode = error.response?.statusCode;

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      message = 'انتهت مهلة الاتصال، تحقق من الإنترنت';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'تعذّر الاتصال بالخادم';
    } else if (error.response != null) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message'];
        if (msg is String) {
          message = msg;
        } else if (msg is List) {
          message = msg.join(', ');
        } else if (msg is Map) {
          message = msg['message']?.toString() ?? message;
        }
      }

      switch (statusCode) {
        case 400:
          message = message.isEmpty ? 'طلب غير صحيح' : message;
          break;
        case 401:
          message = 'غير مصرّح، يرجى تسجيل الدخول';
          break;
        case 403:
          message = message.isEmpty ? 'ليس لديك صلاحية' : message;
          break;
        case 404:
          message = message.isEmpty ? 'العنصر غير موجود' : message;
          break;
        case 409:
          message = message.isEmpty ? 'تعارض في البيانات' : message;
          break;
        case 500:
          message = 'خطأ في الخادم، حاول لاحقاً';
          break;
      }
    }

    return ApiException(message: message, statusCode: statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => message;
}