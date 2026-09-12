//import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// import 'package:vyra/core/error/exceptions.dart';
// import 'package:vyra/core/helpers/json_parser.dart';
// import 'package:vyra/features/auth/data/config/oauth_config.dart';
// import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
// import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
// import 'package:vyra/features/auth/domain/entities/auth_session.dart';
// import 'package:vyra/features/auth/domain/providers/auth_provider.dart';
//
// class FacebookAuthProvider implements AuthProvider {
//   FacebookAuthProvider({
//     required OAuthConfig config,
//     FacebookAuth? facebookAuth,
//   }) : _config = config,
//        _facebookAuth = facebookAuth ?? FacebookAuth.instance;
//
//   final OAuthConfig _config;
//   final FacebookAuth _facebookAuth;
//
//   @override
//   AuthProviderType get type => AuthProviderType.facebook;
//
//   @override
//   bool get isConfigured => _config.isFacebookConfigured;
//
//   @override
//   Future<AuthSession> authenticate({AuthCredentials? credentials}) async {
//     if (!isConfigured) {
//       throw const AuthProviderNotConfiguredException(
//         'Facebook Sign-In is not configured',
//       );
//     }
//
//     final result = await _facebookAuth.login(
//       permissions: const ['email', 'public_profile'],
//     );
//
//     switch (result.status) {
//       case LoginStatus.cancelled:
//         throw const AuthCancelledException();
//       case LoginStatus.failed:
//       case LoginStatus.operationInProgress:
//         throw AuthenticationException(
//           result.message ?? 'Facebook Sign-In failed',
//         );
//       case LoginStatus.success:
//         break;
//     }
//
//     final accessToken = result.accessToken?.token;
//     if (accessToken == null || accessToken.isEmpty) {
//       throw const AuthenticationException(
//         'Facebook Sign-In did not return a token',
//       );
//     }
//
//     Map<String, dynamic> profile = const {};
//     try {
//       profile = JsonParser.asMap(await _facebookAuth.getUserData());
//     } catch (_) {
//       profile = const {};
//     }
//
//     final picture = JsonParser.asMap(profile['picture']);
//     final pictureData = JsonParser.asMap(picture['data']);
//
//     return AuthSession(
//       token: accessToken,
//       provider: AuthProviderType.facebook,
//       email: profile['email'] == null
//           ? null
//           : JsonParser.asString(profile['email']),
//       displayName: profile['name'] == null
//           ? null
//           : JsonParser.asString(profile['name']),
//       photoUrl: pictureData['url'] == null
//           ? null
//           : JsonParser.asString(pictureData['url']),
//     );
//   }
//
//   @override
//   Future<void> signOut() async {
//     try {
//       await _facebookAuth.logOut();
//     } catch (_) {
//       // Local session is still cleared by the repository.
//     }
//   }
// }
