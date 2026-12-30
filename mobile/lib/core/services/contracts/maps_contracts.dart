import '../../../shared/models/geo_models.dart';

/// Contrato de exibição e controle de mapa base.
abstract interface class MapProvider {
  Future<void> initialize();
  Future<void> moveCamera(GeoPoint target, {double zoom = 16.0});
  Future<void> setTrafficEnabled(bool enabled);
  Future<void> setNightMode(bool isNight);
  Future<void> dispose();
}

/// Contrato de navegação curva a curva (desacoplado de plugin específico).
abstract interface class NavigationProvider {
  Future<bool> initializeNavigationSession();
  Future<void> startGuidance({
    required GeoPoint destination,
    String? destinationLabel,
    bool avoidTolls = false,
    bool avoidHighways = false,
  });
  Future<void> stopGuidance();
  Future<void> setVoiceGuidanceEnabled(bool enabled);
  Stream<NavigationProgressSnapshot> get progressStream;
}

class NavigationProgressSnapshot {
  const NavigationProgressSnapshot({
    required this.isActive,
    required this.remainingDistanceMeters,
    required this.remainingDurationSeconds,
    this.nextInstruction,
    this.distanceToNextStepMeters,
  });

  final bool isActive;
  final int remainingDistanceMeters;
  final int remainingDurationSeconds;
  final String? nextInstruction;
  final int? distanceToNextStepMeters;
}

/// Contrato para cálculo de rotas alternativas (Routes API).
abstract interface class DirectionsProvider {
  Future<List<RouteOptionSummary>> computeRoutes({
    required GeoPoint origin,
    required GeoPoint destination,
    bool avoidTolls = false,
    bool avoidHighways = false,
  });
}

/// Contrato de pesquisa de destinos (Places API).
abstract interface class PlacesProvider {
  Future<List<PlaceSummary>> searchPlaces(
    String query, {
    GeoPoint? biasLocation,
    String? sessionToken,
  });
}

/// Contrato de geocodificação reversa/direta (Geocoding API).
abstract interface class GeocodingProvider {
  Future<String?> resolveRoadName(GeoPoint point);
}

/// Contrato de localização independente (primeiro e segundo plano).
abstract interface class LocationProvider {
  Stream<DriverLocationFix> get positionStream;
  Future<DriverLocationFix> getLastKnownOrCurrent();
  Future<void> startForegroundTracking();
  Future<void> enableBackgroundTrackingIfPermitted();
  Future<void> stopTracking();
}

/// Camada centralizadora GoogleMapsProvider que orquestra contratos independentes,
/// permitindo adaptadores google_navigation_flutter ou nativos Kotlin/Swift.
class GoogleMapsProvider {
  const GoogleMapsProvider({
    required this.map,
    required this.navigation,
    required this.directions,
    required this.places,
    required this.geocoding,
    required this.location,
  });

  final MapProvider map;
  final NavigationProvider navigation;
  final DirectionsProvider directions;
  final PlacesProvider places;
  final GeocodingProvider geocoding;
  final LocationProvider location;
}
