import 'package:get_it/get_it.dart';
import 'package:vyra/core/di/core_module.dart';
import 'package:vyra/features/auth/di/auth_module.dart';
import 'package:vyra/features/carts/di/carts_module.dart';
import 'package:vyra/features/home/di/home_module.dart';
import 'package:vyra/features/onboarding/di/onboarding_module.dart';
import 'package:vyra/features/products/di/products_module.dart';
import 'package:vyra/features/profile/di/profile_module.dart';
import 'package:vyra/features/users/di/users_module.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  await registerCoreDependencies(sl);
  registerAuthDependencies(sl);
  registerOnboardingDependencies(sl);
  registerProductsDependencies(sl);
  registerCartsDependencies(sl);
  registerUsersDependencies(sl);
  registerHomeDependencies(sl);
  registerProfileDependencies(sl);
}
