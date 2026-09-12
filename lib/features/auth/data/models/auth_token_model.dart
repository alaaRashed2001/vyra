import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';
import 'package:vyra/core/helpers/jwt_decoder.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/entities/auth_session.dart';

class AuthTokenModel {
  const AuthTokenModel({required this.token});

  final String token;

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    final token = JsonParser.asString(json['token']);
    if (token.isEmpty) {
      throw const ParsingException('Login response did not contain a token');
    }
    return AuthTokenModel(token: token);
  }

  Map<String, dynamic> toJson() => {'token': token};

  AuthSession toEntity() {
    return AuthSession(
      token: token,
      provider: AuthProviderType.credentials,
      userId: JwtDecoder.readUserId(token),
    );
  }
}

class AuthSessionModel {
  const AuthSessionModel({
    required this.token,
    required this.provider,
    this.userId,
    this.email,
    this.displayName,
    this.photoUrl,
    this.biometricEnabled = false,
  });

  final String token;
  final AuthProviderType provider;
  final int? userId;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool biometricEnabled;

  factory AuthSessionModel.fromEntity(AuthSession session) {
    return AuthSessionModel(
      token: session.token,
      provider: session.provider,
      userId: session.userId,
      email: session.email,
      displayName: session.displayName,
      photoUrl: session.photoUrl,
      biometricEnabled: session.biometricEnabled,
    );
  }

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final providerName = JsonParser.asString(
      json['provider'],
      fallback: AuthProviderType.credentials.name,
    );
    return AuthSessionModel(
      token: JsonParser.asString(json['token']),
      provider: AuthProviderType.values.firstWhere(
        (type) => type.name == providerName,
        orElse: () => AuthProviderType.credentials,
      ),
      userId: JsonParser.asIntOrNull(json['userId']),
      email: json['email'] == null ? null : JsonParser.asString(json['email']),
      displayName: json['displayName'] == null
          ? null
          : JsonParser.asString(json['displayName']),
      photoUrl: json['photoUrl'] == null
          ? null
          : JsonParser.asString(json['photoUrl']),
      biometricEnabled: json['biometricEnabled'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'provider': provider.name,
    'userId': userId,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'biometricEnabled': biometricEnabled,
  };

  AuthSession toEntity() {
    return AuthSession(
      token: token,
      provider: provider,
      userId: userId,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      biometricEnabled: biometricEnabled,
    );
  }
}
