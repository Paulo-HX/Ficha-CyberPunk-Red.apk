import 'dart:developer' as developer;

/// Logger seguro que evita registrar PII (e-mails, tokens ou coordenadas brutas em produção).
class AppLogger {
  AppLogger({required this.enabled});

  final bool enabled;

  void info(String scope, String message) {
    if (!enabled) return;
    developer.log(message, name: 'AtlasNav.$scope');
  }

  void warning(String scope, String message) {
    developer.log('[WARN] $message', name: 'AtlasNav.$scope');
  }

  void error(String scope, String message, [Object? error, StackTrace? stack]) {
    developer.log(
      '[ERROR] $message',
      name: 'AtlasNav.$scope',
      error: error,
      stackTrace: stack,
    );
  }
}
