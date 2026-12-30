import 'dart:async';

import 'package:google_navigation_flutter/google_navigation_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/services/contracts/maps_contracts.dart';
import '../../../shared/models/geo_models.dart';

/// Adaptador isolado do plugin google_navigation_flutter para a Prova Técnica (Etapa 2).
/// Encapsula GoogleMapsNavigationViewController e GoogleMapsNavigator atrás de
/// MapProvider e NavigationProvider, permitindo substituição limpa pelo fallback Kotlin.
class GoogleNavAdapter implements MapProvider, NavigationProvider {
  GoogleNavAdapter();

  GoogleNavigationViewController? _viewController;
  bool _sessionInitialized = false;
  bool _guidanceActive = false;
  int _lastRemainingMeters = 0;
  int _lastRemainingSeconds = 0;

  final List<StreamSubscription<Object?>> _subscriptions =
      <StreamSubscription<Object?>>[];
  final StreamController<NavigationProgressSnapshot> _progressController =
      StreamController<NavigationProgressSnapshot>.broadcast();
  final StreamController<GeoPoint> _roadSnappedLocationController =
      StreamController<GeoPoint>.broadcast();
  final StreamController<String> _diagnosticEventsController =
      StreamController<String>.broadcast();

  Stream<GeoPoint> get roadSnappedLocationStream =>
      _roadSnappedLocationController.stream;
  Stream<String> get diagnosticEventsStream => _diagnosticEventsController.stream;
  bool get isSessionInitialized => _sessionInitialized;
  bool get isGuidanceActive => _guidanceActive;

  void attachViewController(GoogleNavigationViewController controller) {
    _viewController = controller;
    _emitDiagnostic('GoogleNavigationViewController anexado com sucesso.');
  }

  @override
  Future<void> initialize() async {
    final controller = _viewController;
    if (controller == null) return;
    await controller.setMyLocationEnabled(true);
    _emitDiagnostic('Camada de localização no mapa habilitada.');
  }

  @override
  Future<void> moveCamera(GeoPoint target, {double zoom = 16.0}) async {
    final controller = _viewController;
    if (controller == null) {
      throw const MapProviderFailure(
        'Controlador de mapa ainda não foi inicializado.',
        code: 'MAP_NOT_READY',
      );
    }
    await controller.moveCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(latitude: target.latitude, longitude: target.longitude),
        zoom,
      ),
    );
  }

  @override
  Future<void> setTrafficEnabled(bool enabled) async {
    final controller = _viewController;
    if (controller == null) return;
    await controller.setTrafficEnabled(enabled);
  }

  @override
  Future<void> setNightMode(bool isNight) async {
    final controller = _viewController;
    if (controller == null) return;
    await controller.setMapColorScheme(
      isNight ? MapColorScheme.dark : MapColorScheme.light,
    );
  }

  @override
  Future<bool> initializeNavigationSession() async {
    if (_sessionInitialized) return true;
    try {
      final accepted = await GoogleMapsNavigator.areTermsAccepted();
      if (!accepted) {
        final userAccepted = await GoogleMapsNavigator.showTermsAndConditionsDialog(
          AppConstants.appName,
          AppConstants.appName,
        );
        if (!userAccepted) {
          _emitDiagnostic('Termos do Google Navigation SDK recusados pelo usuário.');
          throw const MapProviderFailure(
            'É necessário aceitar os termos de navegação para iniciar a prova técnica.',
            code: 'TERMS_NOT_ACCEPTED',
          );
        }
      }

      await GoogleMapsNavigator.initializeNavigationSession(
        taskRemovedBehavior: TaskRemovedBehavior.continueService,
      );
      await _registerListeners();
      await GoogleMapsNavigator.setAudioGuidance(
        NavigationAudioGuidanceSettings(
          guidanceType: NavigationAudioGuidanceType.alertsAndGuidance,
        ),
      );
      _sessionInitialized = true;
      _emitDiagnostic(
        'Sessão GoogleMapsNavigator inicializada (TaskRemovedBehavior.continueService).',
      );
      return true;
    } on MapProviderFailure {
      rethrow;
    } catch (error) {
      _emitDiagnostic('Erro ao inicializar sessão Navigation SDK: $error');
      throw MapProviderFailure(
        'Falha ao inicializar Navigation SDK: $error',
        code: 'NAV_INIT_FAILED',
      );
    }
  }

  @override
  Future<void> startGuidance({
    required GeoPoint destination,
    String? destinationLabel,
    bool avoidTolls = false,
    bool avoidHighways = false,
  }) async {
    if (!_sessionInitialized) {
      await initializeNavigationSession();
    }

    try {
      final destinations = Destinations(
        waypoints: <NavigationWaypoint>[
          NavigationWaypoint.withLatLngTarget(
            title: destinationLabel ?? 'Destino PoC',
            target: LatLng(
              latitude: destination.latitude,
              longitude: destination.longitude,
            ),
          ),
        ],
        routingOptions: RoutingOptions(
          travelMode: NavigationTravelMode.driving,
          avoidTolls: avoidTolls,
          avoidHighways: avoidHighways,
        ),
        displayOptions: NavigationDisplayOptions(
          showDestinationMarkers: true,
        ),
      );

      final status = await GoogleMapsNavigator.setDestinations(destinations);
      if (status != NavigationRouteStatus.statusOk) {
        _emitDiagnostic('setDestinations retornou status: ${status.name}');
        throw MapProviderFailure(
          'Não foi possível calcular rota na prova técnica (${status.name}).',
          code: status.name,
        );
      }

      await GoogleMapsNavigator.startGuidance();
      await _viewController?.setNavigationUIEnabled(true);
      await _viewController?.followMyLocation(CameraPerspective.tilted);
      _guidanceActive = true;
      _emitDiagnostic('Navegação ativa iniciada com orientação por voz e câmera 3D.');
    } on MapProviderFailure {
      rethrow;
    } catch (error) {
      _emitDiagnostic('Falha ao iniciar guia curva a curva: $error');
      throw MapProviderFailure(
        'Erro ao iniciar navegação ativa: $error',
        code: 'START_GUIDANCE_FAILED',
      );
    }
  }

  @override
  Future<void> stopGuidance() async {
    try {
      if (_guidanceActive) {
        await GoogleMapsNavigator.stopGuidance();
      }
      await GoogleMapsNavigator.clearDestinations();
      await _viewController?.setNavigationUIEnabled(false);
      _guidanceActive = false;
      _lastRemainingMeters = 0;
      _lastRemainingSeconds = 0;
      _progressController.add(
        const NavigationProgressSnapshot(
          isActive: false,
          remainingDistanceMeters: 0,
          remainingDurationSeconds: 0,
        ),
      );
      _emitDiagnostic('Navegação encerrada e destinos limpos com segurança.');
    } catch (error) {
      throw MapProviderFailure(
        'Falha ao encerrar navegação: $error',
        code: 'STOP_GUIDANCE_FAILED',
      );
    }
  }

  @override
  Future<void> setVoiceGuidanceEnabled(bool enabled) async {
    await GoogleMapsNavigator.setAudioGuidance(
      NavigationAudioGuidanceSettings(
        guidanceType: enabled
            ? NavigationAudioGuidanceType.alertsAndGuidance
            : NavigationAudioGuidanceType.silent,
      ),
    );
    _emitDiagnostic(
      enabled ? 'Orientação por voz ativada.' : 'Orientação por voz silenciada.',
    );
  }

  @override
  Stream<NavigationProgressSnapshot> get progressStream => _progressController.stream;

  Future<void> _registerListeners() async {
    await _cancelListeners();

    final locationSub =
        await GoogleMapsNavigator.setRoadSnappedLocationUpdatedListener((event) {
      _roadSnappedLocationController.add(
        GeoPoint(
          latitude: event.location.latitude,
          longitude: event.location.longitude,
        ),
      );
    });
    _subscriptions.add(locationSub);

    final remainingSub =
        await GoogleMapsNavigator.setOnRemainingTimeOrDistanceChangedListener((event) {
      _lastRemainingMeters = event.remainingDistance.round();
      _lastRemainingSeconds = event.remainingTime.round();
      _progressController.add(
        NavigationProgressSnapshot(
          isActive: _guidanceActive,
          remainingDistanceMeters: _lastRemainingMeters,
          remainingDurationSeconds: _lastRemainingSeconds,
        ),
      );
    });
    _subscriptions.add(remainingSub);

    final rerouteSub = await GoogleMapsNavigator.setOnReroutingListener(() {
      _emitDiagnostic('Evento onRerouting disparado (desvio ou atualização de rota).');
    });
    _subscriptions.add(rerouteSub);

    final arrivalSub = await GoogleMapsNavigator.setOnArrivalListener((event) {
      _guidanceActive = false;
      _emitDiagnostic('Evento onArrival disparado no destino: ${event.waypoint.title}.');
      _progressController.add(
        const NavigationProgressSnapshot(
          isActive: false,
          remainingDistanceMeters: 0,
          remainingDurationSeconds: 0,
        ),
      );
    });
    _subscriptions.add(arrivalSub);
  }

  Future<void> _cancelListeners() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
  }

  void _emitDiagnostic(String message) {
    if (!_diagnosticEventsController.isClosed) {
      _diagnosticEventsController.add(message);
    }
  }

  @override
  Future<void> dispose() async {
    await _cancelListeners();
    if (_sessionInitialized) {
      await GoogleMapsNavigator.cleanup();
      _sessionInitialized = false;
    }
    _guidanceActive = false;
    await _progressController.close();
    await _roadSnappedLocationController.close();
    await _diagnosticEventsController.close();
  }
}
