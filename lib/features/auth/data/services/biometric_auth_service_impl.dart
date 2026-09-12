import 'package:local_auth/local_auth.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/features/auth/domain/entities/biometric_capability.dart';
import 'package:vyra/features/auth/domain/services/biometric_auth_service.dart';

class BiometricAuthServiceImpl implements BiometricAuthService {
  BiometricAuthServiceImpl({LocalAuthentication? localAuthentication})
    : _localAuthentication = localAuthentication ?? LocalAuthentication();

  final LocalAuthentication _localAuthentication;

  @override
  Future<BiometricCapability> getCapability() async {
    try {
      final isDeviceSupported = await _localAuthentication.isDeviceSupported();
      final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;
      final enrolled = await _localAuthentication.getAvailableBiometrics();

      return BiometricCapability(
        isDeviceSupported: isDeviceSupported,
        canCheckBiometrics: canCheckBiometrics,
        availableMethods: enrolled.map(_mapBiometricType).toSet(),
      );
    } on LocalAuthException catch (error) {
      throw _mapException(error);
    } catch (_) {
      return const BiometricCapability.unsupported();
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _localAuthentication.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (error) {
      throw _mapException(error);
    }
  }

  BiometricMethod _mapBiometricType(BiometricType type) {
    switch (type) {
      case BiometricType.fingerprint:
        return BiometricMethod.fingerprint;
      case BiometricType.face:
        return BiometricMethod.face;
      case BiometricType.iris:
        return BiometricMethod.iris;
      case BiometricType.strong:
        return BiometricMethod.strong;
      case BiometricType.weak:
        return BiometricMethod.weak;
    }
  }

  AppException _mapException(LocalAuthException error) {
    switch (error.code) {
      case LocalAuthExceptionCode.userCanceled:
      case LocalAuthExceptionCode.systemCanceled:
      case LocalAuthExceptionCode.userRequestedFallback:
        return const AuthCancelledException();
      case LocalAuthExceptionCode.noBiometricsEnrolled:
      case LocalAuthExceptionCode.noCredentialsSet:
        return const BiometricNotEnrolledException();
      case LocalAuthExceptionCode.noBiometricHardware:
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
      case LocalAuthExceptionCode.uiUnavailable:
        return const BiometricNotAvailableException();
      case LocalAuthExceptionCode.timeout:
        return const RequestTimeoutException(
          'Biometric authentication timed out',
        );
      default:
        return BiometricException(
          error.description ?? 'Biometric authentication failed',
        );
    }
  }
}
