import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/auth_credentials.dart';
import 'package:vyra/features/auth/domain/entities/auth_provider_type.dart';
import 'package:vyra/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/login_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/login_with_provider_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/logout_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/set_biometric_enabled_usecase.dart';
import 'package:vyra/features/auth/domain/usecases/unlock_with_biometrics_usecase.dart';
import 'package:vyra/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required LoginUseCase loginUseCase,
    required LoginWithProviderUseCase loginWithProviderUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required UnlockWithBiometricsUseCase unlockWithBiometricsUseCase,
    required SetBiometricEnabledUseCase setBiometricEnabledUseCase,
  }) : _loginUseCase = loginUseCase,
       _loginWithProviderUseCase = loginWithProviderUseCase,
       _logoutUseCase = logoutUseCase,
       _checkAuthStatusUseCase = checkAuthStatusUseCase,
       _unlockWithBiometricsUseCase = unlockWithBiometricsUseCase,
       _setBiometricEnabledUseCase = setBiometricEnabledUseCase,
       super(const AuthInitial());

  final LoginUseCase _loginUseCase;
  final LoginWithProviderUseCase _loginWithProviderUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final UnlockWithBiometricsUseCase _unlockWithBiometricsUseCase;
  final SetBiometricEnabledUseCase _setBiometricEnabledUseCase;

  Future<void> checkSession() async {
    emit(const AuthLoading());
    final result = await _checkAuthStatusUseCase(const NoParams());
    result.fold((_) => emit(const Unauthenticated()), (status) {
      if (!status.isAuthenticated || status.session == null) {
        emit(const Unauthenticated());
        return;
      }
      if (status.requiresBiometricUnlock) {
        emit(AuthLocked(status.session!));
        return;
      }
      emit(Authenticated(status.session!));
    });
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    final result = await _loginUseCase(
      AuthCredentials(username: username, password: password),
    );
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (session) => emit(Authenticated(session)),
    );
  }

  Future<void> loginWithGoogle() => loginWithProvider(AuthProviderType.google);

  Future<void> loginWithFacebook() =>
      loginWithProvider(AuthProviderType.facebook);

  Future<void> loginWithGithub() => loginWithProvider(AuthProviderType.github);

  Future<void> loginWithProvider(AuthProviderType type) async {
    emit(const AuthLoading());
    final result = await _loginWithProviderUseCase(type);
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (session) => emit(Authenticated(session)),
    );
  }

  Future<void> unlockWithBiometrics() async {
    emit(const AuthLoading());
    final result = await _unlockWithBiometricsUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (session) => emit(Authenticated(session)),
    );
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final previous = state;
    final result = await _setBiometricEnabledUseCase(enabled);
    result.fold((failure) {
      if (previous is Authenticated) {
        emit(Authenticated(previous.session));
      } else {
        emit(AuthFailureState(failure));
      }
    }, (session) => emit(Authenticated(session)));
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    final result = await _logoutUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (_) => emit(const Unauthenticated()),
    );
  }
}
