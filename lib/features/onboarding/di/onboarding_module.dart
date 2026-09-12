import 'package:get_it/get_it.dart';
import 'package:vyra/core/storage/local_storage.dart';
import 'package:vyra/features/onboarding/presentation/cubit/onboarding_cubit.dart';

void registerOnboardingDependencies(GetIt sl) {
  sl.registerLazySingleton(() => OnboardingCubit(sl<LocalStorage>()));
}
