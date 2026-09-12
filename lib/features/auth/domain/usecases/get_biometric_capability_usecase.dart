import 'package:dartz/dartz.dart';
import 'package:vyra/core/error/exception_mapper.dart';
import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/error/failures.dart';
import 'package:vyra/core/usecases/usecase.dart';
import 'package:vyra/features/auth/domain/entities/biometric_capability.dart';
import 'package:vyra/features/auth/domain/services/biometric_auth_service.dart';

class GetBiometricCapabilityUseCase
    implements UseCase<BiometricCapability, NoParams> {
  const GetBiometricCapabilityUseCase(this._biometricAuthService);

  final BiometricAuthService _biometricAuthService;

  @override
  Future<Either<Failure, BiometricCapability>> call(NoParams params) async {
    try {
      return Right(await _biometricAuthService.getCapability());
    } on AppException catch (error) {
      return Left(ExceptionMapper.map(error));
    } catch (_) {
      return const Right(BiometricCapability.unsupported());
    }
  }
}
