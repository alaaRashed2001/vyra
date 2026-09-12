import 'package:vyra/core/constants/api_constants.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/response_parser.dart';
import 'package:vyra/features/auth/data/models/auth_token_model.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';

abstract class AuthRemoteDataSource {
  Future<AuthTokenModel> login(AuthCredentials credentials);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthTokenModel> login(AuthCredentials credentials) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.login,
      data: {
        'username': credentials.username,
        'password': credentials.password,
      },
    );

    final data = response.data;
    if (data is String) {
      throw UnauthorizedException(data);
    }

    return AuthTokenModel.fromJson(ResponseParser.object(data));
  }
}
