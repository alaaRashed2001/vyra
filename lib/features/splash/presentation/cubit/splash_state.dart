import 'package:equatable/equatable.dart';

sealed class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => [];
}

final class SplashInitial extends SplashState {
  const SplashInitial();
}

final class SplashReady extends SplashState {
  const SplashReady({required this.onboardingCompleted, this.pendingRoute});

  final bool onboardingCompleted;
  final String? pendingRoute;

  @override
  List<Object?> get props => [onboardingCompleted, pendingRoute];
}
