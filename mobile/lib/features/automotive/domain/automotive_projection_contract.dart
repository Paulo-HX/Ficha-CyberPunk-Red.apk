import 'package:equatable/equatable.dart';

/// Classificação honesta de disponibilidade por plataforma automotiva.
enum AutomotivePlatformStatus {
  compatibleAndImplemented('Compatível e implementado'),
  compatibleInTheoryNotImplemented(
    'Compatível em teoria, mas ainda não implementado',
  ),
  unsupportedOrUnvalidated('Não suportado ou não validado');

  const AutomotivePlatformStatus(this.label);
  final String label;
}

enum AutomotiveTargetPlatform {
  androidAuto,
  appleCarPlay,
  androidAutomotiveOs,
}

class AutomotiveCapabilityAuditEntry extends Equatable {
  const AutomotiveCapabilityAuditEntry({
    required this.platform,
    required this.title,
    required this.status,
    required this.technicalNote,
  });

  final AutomotiveTargetPlatform platform;
  final String title;
  final AutomotivePlatformStatus status;
  final String technicalNote;

  @override
  List<Object?> get props => <Object?>[platform, title, status, technicalNote];
}

/// Estado estritamente limpo de projeção para tela automotiva.
/// POR REGRA DE SEGURANÇA AO VOLANTE (Play Store / CarPlay):
/// nunca inclui loja, roleta, conquistas, check-ins ou promoções.
class AutomotiveProjectionState extends Equatable {
  const AutomotiveProjectionState({
    required this.isConnected,
    required this.isNavigating,
    required this.activeSkinId,
    required this.effectiveVehicleSkinId,
    required this.activeVoiceId,
    this.nextManeuverText = '',
    this.streetName = '',
    this.distanceToManeuverMeters = 0,
    this.remainingDistanceMeters = 0,
    this.etaFormatted = '',
    this.laneGuidanceHint,
    this.routeStatusLabel = 'Pronto',
  });

  final bool isConnected;
  final bool isNavigating;
  final String activeSkinId;
  final String effectiveVehicleSkinId;
  final String activeVoiceId;
  final String nextManeuverText;
  final String streetName;
  final int distanceToManeuverMeters;
  final int remainingDistanceMeters;
  final String etaFormatted;
  final String? laneGuidanceHint;
  final String routeStatusLabel;

  /// Verifica se uma skin precisa de fallback seguro de contraste na central multimídia.
  static String resolveSafeVehicleSkinId(String requestedSkinId) {
    const vehicleHighLegibilitySkins = <String>{
      'standard',
      'obsidian-grid',
      'slate-harbor',
      'cyber-city',
    };
    if (vehicleHighLegibilitySkins.contains(requestedSkinId)) {
      return requestedSkinId;
    }
    return 'standard';
  }

  factory AutomotiveProjectionState.fromActiveSession({
    required bool isConnected,
    required bool isNavigating,
    required String requestedSkinId,
    required String activeVoiceId,
    required String nextManeuverText,
    required String streetName,
    required int distanceToManeuverMeters,
    required int remainingDistanceMeters,
    required String etaFormatted,
    String? laneGuidanceHint,
  }) {
    return AutomotiveProjectionState(
      isConnected: isConnected,
      isNavigating: isNavigating,
      activeSkinId: requestedSkinId,
      effectiveVehicleSkinId: resolveSafeVehicleSkinId(requestedSkinId),
      activeVoiceId: activeVoiceId,
      nextManeuverText: nextManeuverText,
      streetName: streetName,
      distanceToManeuverMeters: distanceToManeuverMeters,
      remainingDistanceMeters: remainingDistanceMeters,
      etaFormatted: etaFormatted,
      laneGuidanceHint: laneGuidanceHint,
      routeStatusLabel: isNavigating ? 'Em rota ativa' : 'Aguardando destino',
    );
  }

  @override
  List<Object?> get props => <Object?>[
        isConnected,
        isNavigating,
        activeSkinId,
        effectiveVehicleSkinId,
        activeVoiceId,
        nextManeuverText,
        streetName,
        distanceToManeuverMeters,
        remainingDistanceMeters,
        etaFormatted,
        laneGuidanceHint,
        routeStatusLabel,
      ];
}

/// Contrato de preparação para integração futura Android Auto / CarPlay / AAOS.
abstract class AutomotiveBridgeContract {
  List<AutomotiveCapabilityAuditEntry> auditCurrentCapabilities();

  Stream<bool> get connectionStateStream;

  Future<void> syncProjectionState(AutomotiveProjectionState state);

  Future<void> handleHeadUnitDisconnected();
}

class PreparedAutomotiveBridge implements AutomotiveBridgeContract {
  const PreparedAutomotiveBridge();

  @override
  List<AutomotiveCapabilityAuditEntry> auditCurrentCapabilities() {
    return const <AutomotiveCapabilityAuditEntry>[
      AutomotiveCapabilityAuditEntry(
        platform: AutomotiveTargetPlatform.androidAuto,
        title: 'Android Auto (Projeção)',
        status: AutomotivePlatformStatus.compatibleInTheoryNotImplemented,
        technicalNote:
            'google_navigation_flutter ^0.13.0 suporta AndroidAutoBaseScreen e CarAppService, mas AndroidManifest.xml e build.gradle.kts ainda não possuem as declarações de projeção e testes DHU.',
      ),
      AutomotiveCapabilityAuditEntry(
        platform: AutomotiveTargetPlatform.appleCarPlay,
        title: 'Apple CarPlay',
        status: AutomotivePlatformStatus.compatibleInTheoryNotImplemented,
        technicalNote:
            'Plugin prevê BaseCarSceneDelegate, porém o projeto mobile/ios ainda não foi gerado nem validado em Xcode/entitlement CarPlay.',
      ),
      AutomotiveCapabilityAuditEntry(
        platform: AutomotiveTargetPlatform.androidAutomotiveOs,
        title: 'Android Automotive OS (AAOS)',
        status: AutomotivePlatformStatus.unsupportedOrUnvalidated,
        technicalNote:
            'Sistema embarcado nativo distinto de Android Auto; não validado nem configurado nesta etapa.',
      ),
    ];
  }

  @override
  Stream<bool> get connectionStateStream => const Stream<bool>.empty();

  @override
  Future<void> syncProjectionState(AutomotiveProjectionState state) async {
    // Ponto único de acoplamento quando o CarAppService nativo for ativado.
  }

  @override
  Future<void> handleHeadUnitDisconnected() async {
    // Mantém a rota ativa no aparelho sem reinicializar a sessão do Navigator.
  }
}
