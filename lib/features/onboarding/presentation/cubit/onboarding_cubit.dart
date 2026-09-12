import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/onboarding/presentation/cubit/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._localStorage) : super(const OnboardingState());

  final LocalStorage _localStorage;

  Future<void> load() async {
    final completed =
        await _localStorage.readBool(StorageKeys.onboardingCompleted) ?? false;
    emit(OnboardingState(completed: completed, loaded: true));
  }

  Future<void> complete() async {
    await _localStorage.writeBool(StorageKeys.onboardingCompleted, true);
    emit(const OnboardingState(completed: true, loaded: true));
  }
}
