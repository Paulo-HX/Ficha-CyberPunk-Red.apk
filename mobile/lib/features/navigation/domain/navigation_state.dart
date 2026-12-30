import 'package:equatable/equatable.dart';

import '../../../shared/models/geo_models.dart';

enum NavigationPhase {
  idle,
  previewingRoutes,
  navigating,
  rerouting,
  arrived,
}

class NavigationState extends Equatable {
  const NavigationState({
    required this.phase,
    required this.voiceGuidanceEnabled,
    required this.avoidTolls,
    required this.avoidHighways,
    this.destination,
    this.selectedRoute,
    this.alternatives = const [],
  });

  const NavigationState.initial()
      : phase = NavigationPhase.idle,
        voiceGuidanceEnabled = true,
        avoidTolls = false,
        avoidHighways = false,
        destination = null,
        selectedRoute = null,
        alternatives = const [];

  final NavigationPhase phase;
  final bool voiceGuidanceEnabled;
  final bool avoidTolls;
  final bool avoidHighways;
  final PlaceSummary? destination;
  final RouteOptionSummary? selectedRoute;
  final List<RouteOptionSummary> alternatives;

  @override
  List<Object?> get props => [
        phase,
        voiceGuidanceEnabled,
        avoidTolls,
        avoidHighways,
        destination,
        selectedRoute,
        alternatives,
      ];
}
