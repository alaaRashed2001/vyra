class OAuthConfig {
  const OAuthConfig({
    this.googleClientId = '',
    this.googleServerClientId = '',
    this.facebookAppId = '',
    this.githubClientId = '',
    this.githubRedirectUri = 'vyra://auth',
    this.githubTokenExchangeUrl = '',
    this.githubClientSecret = '',
  });

  factory OAuthConfig.fromEnvironment() {
    return const OAuthConfig(
      googleClientId: String.fromEnvironment('GOOGLE_CLIENT_ID'),
      googleServerClientId: String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
      facebookAppId: String.fromEnvironment('FACEBOOK_APP_ID'),
      githubClientId: String.fromEnvironment('GITHUB_CLIENT_ID'),
      githubRedirectUri: String.fromEnvironment(
        'GITHUB_REDIRECT_URI',
        defaultValue: 'vyra://auth',
      ),
      githubTokenExchangeUrl: String.fromEnvironment(
        'GITHUB_TOKEN_EXCHANGE_URL',
      ),
      githubClientSecret: String.fromEnvironment('GITHUB_CLIENT_SECRET'),
    );
  }

  final String googleClientId;
  final String googleServerClientId;
  final String facebookAppId;
  final String githubClientId;
  final String githubRedirectUri;
  final String githubTokenExchangeUrl;
  final String githubClientSecret;

  /// Google Sign-In can also be configured via platform files such as
  /// `google-services.json` / `GoogleService-Info.plist`.
  bool get isGoogleConfigured => true;

  bool get isFacebookConfigured => facebookAppId.isNotEmpty;

  bool get isGithubConfigured =>
      githubClientId.isNotEmpty &&
      (githubTokenExchangeUrl.isNotEmpty || githubClientSecret.isNotEmpty);
}
