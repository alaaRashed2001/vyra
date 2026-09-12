import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/entities/user_write_params.dart';
import 'package:vyra/features/users/domain/usecases/create_user_usecase.dart';
import 'package:vyra/features/users/domain/usecases/get_users_usecase.dart';
import 'package:vyra/features/users/presentation/cubit/users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  UsersCubit({
    required GetUsersUseCase getUsersUseCase,
    required CreateUserUseCase createUserUseCase,
  }) : _getUsersUseCase = getUsersUseCase,
       _createUserUseCase = createUserUseCase,
       super(const UsersInitial());

  final GetUsersUseCase _getUsersUseCase;
  final CreateUserUseCase _createUserUseCase;

  Future<void> load({bool refresh = false}) async {
    if (!refresh || state is! UsersLoaded) {
      emit(const UsersLoading());
    } else {
      final current = state as UsersLoaded;
      emit(
        UsersLoaded(
          users: current.users,
          query: current.query,
          isRefreshing: true,
        ),
      );
    }

    final result = await _getUsersUseCase(const NoParams());
    if (isClosed) return;
    result.fold((failure) => emit(UsersFailure(failure)), (users) {
      final query = state is UsersLoaded ? (state as UsersLoaded).query : '';
      emit(UsersLoaded(users: users, query: query));
    });
  }

  void search(String query) {
    final current = state;
    if (current is! UsersLoaded) return;
    emit(UsersLoaded(users: current.users, query: query));
  }

  Future<void> retry() => load();

  Future<void> refresh() => load(refresh: true);

  Future<User?> create(UserWriteParams params) async {
    final result = await _createUserUseCase(params);
    return result.fold((_) => null, (user) => user);
  }
}
