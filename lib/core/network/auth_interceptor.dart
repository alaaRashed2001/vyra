import 'package:dio/dio.dart';
import 'package:vyra/core/constants/api_constants.dart';
import 'package:vyra/core/storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublicLogin = options.uri.path.endsWith(ApiEndpoints.login);
    if (!isPublicLogin) {
      try {
        final token = await _tokenStorage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      } catch (_) {
        // Continue without a token if secure storage is unavailable.
      }
    }

    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }
}
