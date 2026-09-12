import 'package:equatable/equatable.dart';

enum BiometricMethod { fingerprint, face, iris, strong, weak }

class BiometricCapability extends Equatable {
  const BiometricCapability({
    required this.isDeviceSupported,
    required this.canCheckBiometrics,
    required this.availableMethods,
  });

  const BiometricCapability.unsupported()
    : isDeviceSupported = false,
      canCheckBiometrics = false,
      availableMethods = const {};

  final bool isDeviceSupported;
  final bool canCheckBiometrics;
  final Set<BiometricMethod> availableMethods;

  bool get hasFingerprint =>
      availableMethods.contains(BiometricMethod.fingerprint);

  bool get hasFace => availableMethods.contains(BiometricMethod.face);

  bool get hasIris => availableMethods.contains(BiometricMethod.iris);

  bool get canAuthenticate =>
      isDeviceSupported && canCheckBiometrics && availableMethods.isNotEmpty;

  @override
  List<Object?> get props => [
    isDeviceSupported,
    canCheckBiometrics,
    availableMethods,
  ];
}
