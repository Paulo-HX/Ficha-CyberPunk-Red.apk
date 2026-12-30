import 'package:equatable/equatable.dart';

import 'skin_profile.dart';

/// Hierarquia imutável de prioridade durante navegação ativa (1 = máxima, 6 = mínima).
enum NavigationLayerPriority {
  activeRoute(1, 'Rota ativa'),
  vehiclePosition(2, 'Posição e direção do veículo'),
  nextManeuver(3, 'Próxima manobra'),
  safetyAlerts(4, 'Alertas de segurança'),
  traffic(5, 'Trânsito'),
  skinDecoration(6, 'Elementos decorativos da skin');

  const NavigationLayerPriority(this.rank, this.label);

  final int rank;
  final String label;
}

/// Diretrizes calculadas para preservar segurança e legibilidade durante navegação ativa.
class NavigationPriorityDecision extends Equatable {
  const NavigationPriorityDecision({
    required this.isNavigating,
    required this.orderedPriorities,
    required this.allowParallelRoutePolylines,
    required this.allowNativeMarkerReplacement,
    required this.allowDisablingNavigationUI,
    required this.preserveTrafficLayer,
    required this.preserveSafetyAlerts,
    required this.forceAllDrivableRoadsVisible,
    required this.suppressDecorativeBuildings,
    required this.suppressDecorativePoiLabels,
    required this.preferAutoNightMode,
  });

  final bool isNavigating;
  final List<NavigationLayerPriority> orderedPriorities;
  final bool allowParallelRoutePolylines;
  final bool allowNativeMarkerReplacement;
  final bool allowDisablingNavigationUI;
  final bool preserveTrafficLayer;
  final bool preserveSafetyAlerts;
  final bool forceAllDrivableRoadsVisible;
  final bool suppressDecorativeBuildings;
  final bool suppressDecorativePoiLabels;
  final bool preferAutoNightMode;

  @override
  List<Object?> get props => <Object?>[
        isNavigating,
        orderedPriorities,
        allowParallelRoutePolylines,
        allowNativeMarkerReplacement,
        allowDisablingNavigationUI,
        preserveTrafficLayer,
        preserveSafetyAlerts,
        forceAllDrivableRoadsVisible,
        suppressDecorativeBuildings,
        suppressDecorativePoiLabels,
        preferAutoNightMode,
      ];
}

/// Garante prioridade absoluta a rota ativa, veículo, manobra, alertas e trânsito,
/// nunca escondendo informações essenciais nem desativando a UI nativa.
class NavigationPriorityController {
  const NavigationPriorityController();

  static const List<NavigationLayerPriority> hierarchy =
      <NavigationLayerPriority>[
    NavigationLayerPriority.activeRoute,
    NavigationLayerPriority.vehiclePosition,
    NavigationLayerPriority.nextManeuver,
    NavigationLayerPriority.safetyAlerts,
    NavigationLayerPriority.traffic,
    NavigationLayerPriority.skinDecoration,
  ];

  NavigationPriorityDecision evaluate({
    required NavigationVisualState navigationState,
    required ZoomBand zoomBand,
  }) {
    final navigating = navigationState.isNavigating;

    return NavigationPriorityDecision(
      isNavigating: navigating,
      orderedPriorities: hierarchy,
      // Restrições permanentes (ADR_MAP_SKINS V1)
      allowParallelRoutePolylines: false,
      allowNativeMarkerReplacement: false,
      allowDisablingNavigationUI: false,
      preserveTrafficLayer: navigating && navigationState.trafficEnabled,
      preserveSafetyAlerts: true,
      forceAllDrivableRoadsVisible: navigating,
      suppressDecorativeBuildings: navigating && zoomBand == ZoomBand.street,
      suppressDecorativePoiLabels: navigating,
      preferAutoNightMode: navigating,
    );
  }
}
