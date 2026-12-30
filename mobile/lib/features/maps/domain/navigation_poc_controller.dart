import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/permissions/permission_contracts.dart';
import '../../../core/services/contracts/maps_contracts.dart';
import '../../../shared/models/geo_models.dart';
import '../../navigation/data/native_kotlin_nav_adapter.dart';
import '../data/google_nav_adapter.dart';

enum PocCheckStatus {
  pendingDeviceVerification,
  passed,
  blockedMissingConfig,
  failed,
}

class PocCheckItem extends Equatable {
  const PocCheckItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.status,
  });

  final String id;
  final String title;
  final String detail;
  final PocCheckStatus status;

  @override
  List<Object?> get props => [id, title, detail, status];
}

class NavigationPocState extends Equatable {
  const NavigationPocState({
    required this.isCheckingEnvironment,
    required this.isSessionActive,
    required this.isGuidanceActive,
    required this.voiceEnabled,
    required this.routeRequestsUsed,
    required this.maxPocRouteRequests,
    required this.capabilities,
    required this.permissions,
    required this.checks,
    required this.logs,
    this.latestRoadSnappedPoint,
    this.latestProgress,
    this.errorMessage,
  });

  const NavigationPocState.initial({
    this.maxPocRouteRequests = 50,
  })  : isCheckingEnvironment = false,
        isSessionActive = false,
        isGuidanceActive = false,
        voiceEnabled = true,
        routeRequestsUsed = 0,
        capabilities = const PlatformCapabilityReport.unknown(),
        permissions = const PermissionSnapshot.initial(),
        checks = const <PocCheckItem>[
          PocCheckItem(
            id: 'compat',
            title: 'Compatibilidade Flutter e Android',
            detail: 'Flutter >= 3.44, minSdk 24+, coreLibraryDesugaring habilitado.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'map',
            title: 'Exibição do mapa (GoogleMapsNavigationView)',
            detail: 'Depende de MAPS_API_KEY válida no Android e execução física.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'lifecycle',
            title: 'Inicialização e encerramento da navegação',
            detail: 'Termos SDK, initializeNavigationSession() e cleanup().',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'voice',
            title: 'Orientação por voz',
            detail: 'AudioGuidanceType.alertsAndGuidance / silent validado em dispositivo.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'gps',
            title: 'Atualização de localização (road-snapped)',
            detail: 'Listener setRoadSnappedLocationUpdatedListener preparado.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'lockscreen',
            title: 'Funcionamento com tela bloqueada',
            detail: 'Requer validação em campo com Foreground Service + notificação.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'background',
            title: 'Comportamento em segundo plano',
            detail: 'TaskRemovedBehavior.continueService em teste físico.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'network',
            title: 'Perda e recuperação de conexão',
            detail: 'Avaliação de rota cacheada vs. recálculo ao retomar rede.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'stability',
            title: 'Estabilidade em dispositivo Android físico',
            detail: 'Aquece/bateria e ausência de congelamento de bússola/heading.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
          PocCheckItem(
            id: 'limitations',
            title: 'Limitações conhecidas & fallback Kotlin',
            detail: 'Wrapper beta 0.13.0 sem SLA direto; canal Kotlin reservado.',
            status: PocCheckStatus.pendingDeviceVerification,
          ),
        ],
        logs = const <String>[],
        latestRoadSnappedPoint = null,
        latestProgress = null,
        errorMessage = null;

  final bool isCheckingEnvironment;
  final bool isSessionActive;
  final bool isGuidanceActive;
  final bool voiceEnabled;
  final int routeRequestsUsed;
  final int maxPocRouteRequests;
  final PlatformCapabilityReport capabilities;
  final PermissionSnapshot permissions;
  final List<PocCheckItem> checks;
  final List<String> logs;
  final GeoPoint? latestRoadSnappedPoint;
  final NavigationProgressSnapshot? latestProgress;
  final String? errorMessage;

  bool get hasQuotaRemaining => routeRequestsUsed < maxPocRouteRequests;

  bool get canStartDevicePoc =>
      capabilities.meetsMinSdk24 &&
      capabilities.hasMapsApiKey &&
      permissions.hasForegroundLocation;

  NavigationPocState copyWith({
    bool? isCheckingEnvironment,
    bool? isSessionActive,
    bool? isGuidanceActive,
    bool? voiceEnabled,
    int? routeRequestsUsed,
    PlatformCapabilityReport? capabilities,
    PermissionSnapshot? permissions,
    List<PocCheckItem>? checks,
    List<String>? logs,
    GeoPoint? latestRoadSnappedPoint,
    NavigationProgressSnapshot? latestProgress,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NavigationPocState(
      isCheckingEnvironment:
          isCheckingEnvironment ?? this.isCheckingEnvironment,
      isSessionActive: isSessionActive ?? this.isSessionActive,
      isGuidanceActive: isGuidanceActive ?? this.isGuidanceActive,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      routeRequestsUsed: routeRequestsUsed ?? this.routeRequestsUsed,
      maxPocRouteRequests: maxPocRouteRequests,
      capabilities: capabilities ?? this.capabilities,
      permissions: permissions ?? this.permissions,
      checks: checks ?? this.checks,
      logs: logs ?? this.logs,
      latestRoadSnappedPoint:
          latestRoadSnappedPoint ?? this.latestRoadSnappedPoint,
      latestProgress: latestProgress ?? this.latestProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isCheckingEnvironment,
        isSessionActive,
        isGuidanceActive,
        voiceEnabled,
        routeRequestsUsed,
        maxPocRouteRequests,
        capabilities,
        permissions,
        checks,
        logs,
        latestRoadSnappedPoint,
        latestProgress,
        errorMessage,
      ];
}

class NavigationPocController extends Notifier<NavigationPocState> {
  final List<StreamSubscription<Object?>> _subscriptions =
      <StreamSubscription<Object?>>[];
  bool _streamsBound = false;

  @override
  NavigationPocState build() {
    ref.onDispose(() async {
      for (final sub in _subscriptions) {
        await sub.cancel();
      }
      _subscriptions.clear();
    });
    return const NavigationPocState.initial();
  }

  Future<void> inspectPrerequisites() async {
    state = state.copyWith(isCheckingEnvironment: true, clearError: true);
    try {
      final nativeAdapter = ref.read(nativeKotlinNavProvider);
      final permCoordinator = ref.read(permissionCoordinatorProvider);

      final caps = await nativeAdapter.getPlatformCapabilities();
      final perms = await permCoordinator.currentStatus();

      final updatedChecks = state.checks.map((item) {
        if (item.id == 'compat' && caps.nativeBridgeReady) {
          return PocCheckItem(
            id: item.id,
            title: item.title,
            detail:
                'Android API ${caps.sdkInt} (${caps.meetsMinSdk24 ? "compatível >= 24" : "abaixo do mínimo"}).',
            status: caps.meetsMinSdk24
                ? PocCheckStatus.passed
                : PocCheckStatus.failed,
          );
        }
        if (item.id == 'map' && !caps.hasMapsApiKey && caps.nativeBridgeReady) {
          return PocCheckItem(
            id: item.id,
            title: item.title,
            detail:
                'Bloqueado: MAPS_API_KEY não configurada em local.properties (proteção contra uso sem autorização).',
            status: PocCheckStatus.blockedMissingConfig,
          );
        }
        return item;
      }).toList();

      state = state.copyWith(
        isCheckingEnvironment: false,
        capabilities: caps,
        permissions: perms,
        checks: updatedChecks,
        logs: _appendLog(
          state.logs,
          'Diagnóstico local concluído (Android API ${caps.sdkInt}, chave Maps: ${caps.hasMapsApiKey ? "presente" : "ausente"}, notificações: ${perms.notifications.name}).',
        ),
      );
    } on AppFailure catch (failure) {
      state = state.copyWith(
        isCheckingEnvironment: false,
        errorMessage: failure.message,
      );
    }
  }

  Future<void> requestLocationPermission() async {
    final permCoordinator = ref.read(permissionCoordinatorProvider);
    final status = await permCoordinator.requestForegroundLocation();
    final updatedPerms = await permCoordinator.currentStatus();
    state = state.copyWith(
      permissions: updatedPerms,
      logs: _appendLog(
        state.logs,
        'Permissão de localização em primeiro plano: ${status.name}.',
      ),
    );
  }

  Future<void> requestNotificationPermission() async {
    final permCoordinator = ref.read(permissionCoordinatorProvider);
    final status = await permCoordinator.requestNotifications();
    final updatedPerms = await permCoordinator.currentStatus();
    state = state.copyWith(
      permissions: updatedPerms,
      logs: _appendLog(
        state.logs,
        'Permissão de notificações (Foreground Service): ${status.name}.',
      ),
    );
  }

  Future<void> startSdkSession() async {
    if (!state.capabilities.hasMapsApiKey) {
      state = state.copyWith(
        errorMessage:
            'MAPS_API_KEY ausente. Configure a chave Android restrita em android/local.properties antes de iniciar a PoC.',
      );
      return;
    }
    if (!state.permissions.hasForegroundLocation) {
      state = state.copyWith(
        errorMessage:
            'Conceda a permissão de localização em primeiro plano antes de iniciar a prova técnica.',
      );
      return;
    }

    try {
      final GoogleNavAdapter adapter = ref.read(googleNavAdapterProvider);
      _bindAdapterStreams(adapter);
      final initialized = await adapter.initializeNavigationSession();
      state = state.copyWith(
        isSessionActive: initialized,
        clearError: true,
        logs: _appendLog(
          state.logs,
          'Sessão google_navigation_flutter inicializada para prova técnica.',
        ),
      );
    } on AppFailure catch (failure) {
      state = state.copyWith(errorMessage: failure.message);
    }
  }

  Future<void> startTestGuidance({required GeoPoint destination}) async {
    if (!state.isSessionActive) {
      state = state.copyWith(
        errorMessage:
            'Inicialize a sessão do Navigation SDK antes de traçar uma rota de teste.',
      );
      return;
    }
    if (!state.hasQuotaRemaining) {
      state = state.copyWith(
        errorMessage:
            'Limite diário da PoC atingido (${state.routeRequestsUsed}/${state.maxPocRouteRequests} rotas). Interrompendo novos testes por segurança financeira.',
      );
      return;
    }

    try {
      final GoogleNavAdapter adapter = ref.read(googleNavAdapterProvider);
      final nextCount = state.routeRequestsUsed + 1;
      state = state.copyWith(
        routeRequestsUsed: nextCount,
        clearError: true,
      );
      await adapter.startGuidance(
        destination: destination,
        destinationLabel: 'Destino PoC ($nextCount/${state.maxPocRouteRequests})',
      );
      state = state.copyWith(
        isGuidanceActive: true,
        logs: _appendLog(
          state.logs,
          'Rota PoC #$nextCount iniciada (${destination.latitude.toStringAsFixed(5)}, ${destination.longitude.toStringAsFixed(5)}).',
        ),
      );
    } on AppFailure catch (failure) {
      state = state.copyWith(
        isGuidanceActive: false,
        errorMessage: failure.message,
      );
    }
  }

  Future<void> startNearbyGuidanceFromCurrentFix() async {
    final current = state.latestRoadSnappedPoint;
    if (current == null) {
      state = state.copyWith(
        errorMessage:
            'Aguardando sinal GPS real (road-snapped) do aparelho antes de iniciar rota de teste. Nenhuma coordenada simulada será usada.',
      );
      return;
    }
    final nearbyDestination = GeoPoint(
      latitude: current.latitude + 0.0045,
      longitude: current.longitude,
    );
    await startTestGuidance(destination: nearbyDestination);
  }

  Future<void> stopSdkSession() async {
    try {
      final GoogleNavAdapter adapter = ref.read(googleNavAdapterProvider);
      await adapter.stopGuidance();
      state = state.copyWith(
        isSessionActive: false,
        isGuidanceActive: false,
        clearError: true,
        logs: _appendLog(
          state.logs,
          'Navegação encerrada e destinos limpos com segurança.',
        ),
      );
    } on AppFailure catch (failure) {
      state = state.copyWith(errorMessage: failure.message);
    }
  }

  Future<void> toggleVoiceGuidance() async {
    final nextValue = !state.voiceEnabled;
    if (state.isSessionActive) {
      final adapter = ref.read(googleNavAdapterProvider);
      await adapter.setVoiceGuidanceEnabled(nextValue);
    }
    state = state.copyWith(
      voiceEnabled: nextValue,
      logs: _appendLog(
        state.logs,
        'Preferência de voz na PoC: ${nextValue ? "Ativada" : "Silenciada"}.',
      ),
    );
  }

  void _bindAdapterStreams(GoogleNavAdapter adapter) {
    if (_streamsBound) return;
    _streamsBound = true;

    _subscriptions.add(
      adapter.roadSnappedLocationStream.listen((GeoPoint point) {
        state = state.copyWith(latestRoadSnappedPoint: point);
      }),
    );
    _subscriptions.add(
      adapter.progressStream.listen((NavigationProgressSnapshot snapshot) {
        state = state.copyWith(
          isGuidanceActive: snapshot.isActive,
          latestProgress: snapshot,
        );
      }),
    );
    _subscriptions.add(
      adapter.diagnosticEventsStream.listen((String message) {
        state = state.copyWith(logs: _appendLog(state.logs, message));
      }),
    );
  }

  List<String> _appendLog(List<String> current, String entry) {
    final updated = <String>[...current, entry];
    if (updated.length > 30) {
      return updated.sublist(updated.length - 30);
    }
    return updated;
  }
}

final navigationPocControllerProvider =
    NotifierProvider<NavigationPocController, NavigationPocState>(
  NavigationPocController.new,
);
