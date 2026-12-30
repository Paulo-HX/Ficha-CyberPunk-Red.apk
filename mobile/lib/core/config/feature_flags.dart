/// Feature flags enxutas restritas ao núcleo de navegação até aprovação das próximas etapas.
class FeatureFlags {
  const FeatureFlags({
    this.enableGoogleNavigationPlugin = false,
    this.enableNativeKotlinFallback = true,
    this.enableLocationTracking = false,
    this.enableForegroundNavigationService = false,
    this.enableSessionRecovery = false,
  });

  final bool enableGoogleNavigationPlugin;
  final bool enableNativeKotlinFallback;
  final bool enableLocationTracking;
  final bool enableForegroundNavigationService;
  final bool enableSessionRecovery;
}
