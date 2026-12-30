class AppConstants {
  const AppConstants._();

  static const String appName = 'Atlas Nav';
  static const String nativeNavigationChannel =
      'com.atlasarcade.nav/native_navigation';

  // Limites operacionais do núcleo de localização e navegação
  static const double offRouteThresholdMeters = 55.0;
  static const double highAccuracyThresholdMeters = 25.0;
  static const double lowAccuracyThresholdMeters = 80.0;
  static const int searchDebounceMilliseconds = 400;
  static const int minSearchQueryLength = 3;
}
