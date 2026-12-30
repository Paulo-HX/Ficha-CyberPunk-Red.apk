enum AppEnv {
  development,
  staging,
  production,
}

/// Configuração de ambiente injetada via --dart-define (sem segredos hardcoded).
class AppEnvironment {
  const AppEnvironment({
    required this.env,
    required this.apiBaseUrl,
    required this.wsBaseUrl,
    required this.enableDebugLogs,
  });

  final AppEnv env;
  final String apiBaseUrl;
  final String wsBaseUrl;
  final bool enableDebugLogs;

  static AppEnvironment fromDartDefines() {
    const rawEnv = String.fromEnvironment('APP_ENV', defaultValue: 'development');
    const apiBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api-dev.atlasnav.invalid/api/v1',
    );
    const wsBaseUrl = String.fromEnvironment(
      'WS_BASE_URL',
      defaultValue: 'wss://api-dev.atlasnav.invalid/ws',
    );

    final parsedEnv = switch (rawEnv.toLowerCase()) {
      'production' || 'prod' => AppEnv.production,
      'staging' || 'stg' => AppEnv.staging,
      _ => AppEnv.development,
    };

    return AppEnvironment(
      env: parsedEnv,
      apiBaseUrl: apiBaseUrl,
      wsBaseUrl: wsBaseUrl,
      enableDebugLogs: parsedEnv != AppEnv.production,
    );
  }

  String get label => switch (env) {
        AppEnv.development => 'Desenvolvimento',
        AppEnv.staging => 'Homologação',
        AppEnv.production => 'Produção',
      };
}
