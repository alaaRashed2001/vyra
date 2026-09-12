import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/constants/storage_keys.dart';
import 'package:vyra/core/routing/launch_intent.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/splash/presentation/cubit/splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required LocalStorage localStorage,
    required LaunchIntent launchIntent,
  }) : _localStorage = localStorage,
       _launchIntent = launchIntent,
       super(const SplashInitial());

  final LocalStorage _localStorage;
  final LaunchIntent _launchIntent;

  Future<void> bootstrap() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final onboarded =
        await _localStorage.readBool(StorageKeys.onboardingCompleted) ?? false;
    if (isClosed) return;
    emit(
      SplashReady(
        onboardingCompleted: onboarded,
        pendingRoute: _launchIntent.peek(),
      ),
    );
  }
}
