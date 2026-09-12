import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
  const OnboardingState({this.completed = false, this.loaded = false});

  final bool completed;
  final bool loaded;

  @override
  List<Object?> get props => [completed, loaded];
}
