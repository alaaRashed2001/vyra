import 'package:vyra/core/constants/api_constants.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/network/api_client.dart';
import 'package:vyra/core/network/response_parser.dart';
import 'package:vyra/features/users/data/models/user_model.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers();

  Future<UserModel> getUserById(int id);

  Future<UserModel> createUser(UserWriteParams params);

  Future<UserModel> updateUser(UserWriteParams params);

  Future<UserModel> deleteUser(int id);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  const UserRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<UserModel>> getUsers() async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.users);
    return ResponseParser.objectList(
      response.data,
    ).map(UserModel.fromJson).toList();
  }

  @override
  Future<UserModel> getUserById(int id) async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.user(id));
    return UserModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<UserModel> createUser(UserWriteParams params) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.users,
      data: UserModel.fromWriteParams(params).toWriteJson(),
    );
    return UserModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<UserModel> updateUser(UserWriteParams params) async {
    final userId = params.id;
    if (userId == null) {
      throw const ValidationException('User id is required for update');
    }

    final response = await _apiClient.put<dynamic>(
      ApiEndpoints.user(userId),
      data: UserModel.fromWriteParams(params).toWriteJson(),
    );
    return UserModel.fromJson(ResponseParser.object(response.data));
  }

  @override
  Future<UserModel> deleteUser(int id) async {
    final response = await _apiClient.delete<dynamic>(ApiEndpoints.user(id));
    return UserModel.fromJson(ResponseParser.object(response.data));
  }
}
