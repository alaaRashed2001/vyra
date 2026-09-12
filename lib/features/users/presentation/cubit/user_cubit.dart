import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/users/domain/entities/user.dart';
import 'package:vyra/features/users/domain/usecases/get_user_usecase.dart';
import 'package:vyra/features/users/presentation/cubit/user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit(this._getUserUseCase) : super(const UserInitial());

  final GetUserUseCase _getUserUseCase;

  Future<void> load(int userId, {User? preview}) async {
    emit(UserLoading(preview: preview));
    final result = await _getUserUseCase(IdParams(userId));
    if (isClosed) return;
    result.fold(
      (failure) => emit(UserFailure(failure, preview: preview)),
      (user) => emit(UserLoaded(user)),
    );
  }

  Future<void> retry(int userId, {User? preview}) =>
      load(userId, preview: preview);
}
