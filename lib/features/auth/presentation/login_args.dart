class LoginArgs {
  const LoginArgs({this.redirectRoute, this.allowSkip = false});

  final String? redirectRoute;
  final bool allowSkip;
}
