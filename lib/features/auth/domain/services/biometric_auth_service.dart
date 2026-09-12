import 'package:vyra/features/auth/domain/entities/biometric_capability.dart';

abstract class BiometricAuthService {
  Future<BiometricCapability> getCapability();

  Future<bool> authenticate({required String reason});
}
