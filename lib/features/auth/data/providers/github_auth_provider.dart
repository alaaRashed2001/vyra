import 'package:dio/dio.dart';
//import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/network/dio_exception_handler.dart';
import 'package:vyra/features/auth/data/config/oauth_config.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';
import 'package:vyra/features/auth/domain/providers/auth_provider.dart';

class GithubAuthProvider implements AuthProvider {
  GithubAuthProvider({required OAuthConfig config, Dio? httpClient})
    : _config = config,
      _httpClient = httpClient ?? Dio();

  final OAuthConfig _config;
  final Dio _httpClient;

  @override
  AuthProviderType get type => AuthProviderType.github;

  @override
  bool get isConfigured => _config.isGithubConfigured;

  // @override
  // Future<AuthSession> authenticate({AuthCredentials? credentials}) async {
  //   if (!isConfigured) {
  //     throw const AuthProviderNotConfiguredException(
  //       'GitHub Sign-In is not configured',
  //     );
  //   }
  //
  //   final authorizeUri = Uri.https('github.com', '/login/oauth/authorize', {
  //     'client_id': _config.githubClientId,
  //     'redirect_uri': _config.githubRedirectUri,
  //     'scope': 'read:user user:email',
  //   });
  //
  //   late final String callback;
  //   try {
  //     callback = await FlutterWebAuth2.authenticate(
  //       url: authorizeUri.toString(),
  //       callbackUrlScheme: Uri.parse(_config.githubRedirectUri).scheme,
  //     );
  //   } on Exception catch (error) {
  //     final message = error.toString().toLowerCase();
  //     if (message.contains('cancel') || message.contains('cancell')) {
  //       throw const AuthCancelledException();
  //     }
  //     throw const AuthenticationException('GitHub Sign-In failed');
  //   }
  //
  //   final callbackUri = Uri.parse(callback);
  //   final accessTokenFromRedirect = callbackUri.queryParameters['access_token'];
  //   final code = callbackUri.queryParameters['code'];
  //   final token = accessTokenFromRedirect ?? await _exchangeCode(code);
  //
  //   if (token.isEmpty) {
  //     throw const AuthenticationException(
  //       'GitHub Sign-In did not return a token',
  //     );
  //   }
  //
  //   final profile = await _fetchProfile(token);
  //   return AuthSession(
  //     token: token,
  //     provider: AuthProviderType.github,
  //     email: profile['email'],
  //     displayName: profile['name'] ?? profile['login'],
  //     photoUrl: profile['avatarUrl'],
  //   );
  // }
  @override
  Future<AuthSession> authenticate({AuthCredentials? credentials}) async {
    throw const AuthProviderNotConfiguredException(
      'GitHub Sign-In is not configured',
    );
  }

  @override
  Future<void> signOut() async {
    // GitHub OAuth has no client-side session to revoke from Fake Store.
  }

  Future<String> _exchangeCode(String? code) async {
    if (code == null || code.isEmpty) {
      throw const AuthenticationException(
        'GitHub authorization code is missing',
      );
    }

    try {
      if (_config.githubTokenExchangeUrl.isNotEmpty) {
        final response = await _httpClient.post<dynamic>(
          _config.githubTokenExchangeUrl,
          data: {'code': code, 'redirect_uri': _config.githubRedirectUri},
        );
        return JsonParser.asString(
          JsonParser.asMap(response.data)['access_token'],
        );
      }

      final response = await _httpClient.post<dynamic>(
        'https://github.com/login/oauth/access_token',
        data: {
          'client_id': _config.githubClientId,
          'client_secret': _config.githubClientSecret,
          'code': code,
          'redirect_uri': _config.githubRedirectUri,
        },
        options: Options(headers: const {'Accept': 'application/json'}),
      );
      return JsonParser.asString(
        JsonParser.asMap(response.data)['access_token'],
      );
    } on DioException catch (error) {
      throw DioExceptionHandler.toAppException(error);
    }
  }

  Future<Map<String, String?>> _fetchProfile(String token) async {
    try {
      final response = await _httpClient.get<dynamic>(
        'https://api.github.com/user',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );
      final json = JsonParser.asMap(response.data);
      return {
        'login': json['login'] == null
            ? null
            : JsonParser.asString(json['login']),
        'name': json['name'] == null ? null : JsonParser.asString(json['name']),
        'email': json['email'] == null
            ? null
            : JsonParser.asString(json['email']),
        'avatarUrl': json['avatar_url'] == null
            ? null
            : JsonParser.asString(json['avatar_url']),
      };
    } catch (_) {
      return const {};
    }
  }
}
