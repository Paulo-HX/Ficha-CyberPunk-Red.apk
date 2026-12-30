import '../../../shared/models/geo_models.dart';

/// Contrato de persistência mínima local para recuperação de sessão de navegação
/// caso o app seja encerrado durante uma viagem ativa.
abstract interface class NavigationSessionStore {
  Future<void> saveActiveDestination({
    required PlaceSummary destination,
    required bool avoidTolls,
    required bool avoidHighways,
    required DateTime savedAtUtc,
  });

  Future<SavedNavigationSession?> loadRecoverableSession();
  Future<void> clearSession();
}

class SavedNavigationSession {
  const SavedNavigationSession({
    required this.destination,
    required this.avoidTolls,
    required this.avoidHighways,
    required this.savedAtUtc,
  });

  final PlaceSummary destination;
  final bool avoidTolls;
  final bool avoidHighways;
  final DateTime savedAtUtc;
}

/// Ponto de extensão desacoplado para futuros módulos (diferenciais, eventos ou custos)
/// sem alterar o núcleo de navegação.
abstract interface class NavigationLifecycleObserver {
  void onNavigationStarted(PlaceSummary destination);
  void onNavigationEnded({required bool arrived});
  void onSignalDegraded(LocationFixQuality quality);
}
