import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../data/builtin_map_skins.dart';
import '../domain/map_skin.dart';
import 'map_feature_mapper.dart';
import 'navigation_priority_controller.dart';
import 'skin_contrast_validator.dart';
import 'skin_profile.dart';
import 'zoom_style_controller.dart';

/// Capacidades reais expostas pelo renderizador acoplado.
class SdkStyleCapabilities extends Equatable {
  const SdkStyleCapabilities({
    this.supportsJsonMapStyle = true,
    this.supportsColorScheme = true,
    this.supportsForceNightMode = true,
    this.supportsBuildingsToggle = true,
    this.supportsTrafficToggle = true,
    this.supportsCustomStyleDuringNavigation = false,
  });

  /// Perfil conservador que reflete `google_navigation_flutter ^0.13.0`:
  /// `setMapStyle`, `setMapColorScheme`, `setForceNightMode`, `setBuildingsEnabled`
  /// e `setTrafficEnabled` existem na API, mas estilos JSON podem ser parcialmente
  /// ignorados ou sobrepostos durante a UI nativa de navegação.
  static const SdkStyleCapabilities googleNavigationFlutter013 =
      SdkStyleCapabilities(
    supportsJsonMapStyle: true,
    supportsColorScheme: true,
    supportsForceNightMode: true,
    supportsBuildingsToggle: true,
    supportsTrafficToggle: true,
    supportsCustomStyleDuringNavigation: false,
  );

  final bool supportsJsonMapStyle;
  final bool supportsColorScheme;
  final bool supportsForceNightMode;
  final bool supportsBuildingsToggle;
  final bool supportsTrafficToggle;
  final bool supportsCustomStyleDuringNavigation;

  @override
  List<Object?> get props => <Object?>[
        supportsJsonMapStyle,
        supportsColorScheme,
        supportsForceNightMode,
        supportsBuildingsToggle,
        supportsTrafficToggle,
        supportsCustomStyleDuringNavigation,
      ];
}

/// Exceção desacoplada para falhas de aplicação de estilo (ex.: `MapStyleException`).
class MapStyleApplicationException implements Exception {
  const MapStyleApplicationException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'MapStyleApplicationException: $message';
}

/// Contrato desacoplado de destino de renderização (testável sem SDK nativo).
abstract interface class MapStyleTarget {
  SdkStyleCapabilities get capabilities;

  Future<void> applyMapStyleJson(String? styleJson);
  Future<void> applyColorScheme(Brightness brightness);
  Future<void> applyNavigationNightMode(Brightness? forcedBrightness);
  Future<void> setBuildingsEnabled(bool enabled);
  Future<void> setTrafficEnabled(bool enabled);
}

enum SkinRenderStatus {
  applied,
  skippedUnchanged,
  fallbackToStandard,
  keptNativeDuringNavigation,
  unsupportedBySdk,
}

class SkinRenderResult extends Equatable {
  const SkinRenderResult({
    required this.status,
    required this.effectiveSkinId,
    required this.zoomBand,
    required this.priorityDecision,
    this.payload,
    this.contrastReport,
    this.limitationNote,
  });

  final SkinRenderStatus status;
  final String effectiveSkinId;
  final ZoomBand zoomBand;
  final NavigationPriorityDecision priorityDecision;
  final MappedStylePayload? payload;
  final SkinContrastReport? contrastReport;
  final String? limitationNote;

  @override
  List<Object?> get props => <Object?>[
        status,
        effectiveSkinId,
        zoomBand,
        priorityDecision,
        payload,
        contrastReport,
        limitationNote,
      ];
}

/// Adaptador orquestrador do motor visual de skins.
/// - Evita recálculos e chamadas repetidas via cache de chave (`skin|mode|zoom|nav`).
/// - Valida contraste antes de aplicar.
/// - Respeita prioridade absoluta da navegação ativa.
/// - Faz fallback seguro para `Standard` (`styleJson: null`) em caso de erro ou ausência de suporte.
/// - Opera 100% localmente, sem chamadas de API nem tráfego de rede.
class SkinRendererAdapter {
  SkinRendererAdapter({
    MapFeatureMapper? mapper,
    ZoomStyleController? zoomController,
    NavigationPriorityController? priorityController,
    SkinContrastValidator? contrastValidator,
    MapSkin fallbackSkin = BuiltinMapSkins.standard,
  })  : _mapper = mapper ?? const MapFeatureMapper(),
        _zoomController = zoomController ?? ZoomStyleController(),
        _priorityController =
            priorityController ?? const NavigationPriorityController(),
        _contrastValidator = contrastValidator ?? const SkinContrastValidator(),
        _fallbackSkin = fallbackSkin;

  final MapFeatureMapper _mapper;
  final ZoomStyleController _zoomController;
  final NavigationPriorityController _priorityController;
  final SkinContrastValidator _contrastValidator;
  final MapSkin _fallbackSkin;

  MapStyleTarget? _target;
  String? _lastAppliedCacheKey;
  int _applyCount = 0;

  int get applyCount => _applyCount;
  String? get lastAppliedCacheKey => _lastAppliedCacheKey;
  ZoomBand get currentZoomBand => _zoomController.currentBand;

  void attachTarget(MapStyleTarget target) {
    _target = target;
    _lastAppliedCacheKey = null;
  }

  void detachTarget() {
    _target = null;
    _lastAppliedCacheKey = null;
  }

  /// Atualiza a aparência apenas quando skin, brilho, faixa de zoom (com histerese)
  /// ou estado de navegação mudarem efetivamente.
  Future<SkinRenderResult> render({
    required MapSkin skin,
    required Brightness brightness,
    required double zoom,
    NavigationVisualState navigationState = const NavigationVisualState(),
    bool force = false,
  }) async {
    final zoomResolution = _zoomController.resolve(zoom);
    final priority = _priorityController.evaluate(
      navigationState: navigationState,
      zoomBand: zoomResolution.band,
    );

    final candidateProfile = SkinProfile.fromMapSkin(skin, brightness: brightness);
    final report = _contrastValidator.validate(candidateProfile);

    // Fallback preventivo caso a paleta não atinja legibilidade mínima
    final bool contrastFailed = !report.isValid;
    final MapSkin effectiveSkin = contrastFailed ? _fallbackSkin : skin;
    final SkinProfile effectiveProfile = contrastFailed
        ? SkinProfile.fromMapSkin(_fallbackSkin, brightness: brightness)
        : candidateProfile;

    final payload = _mapper.map(
      profile: effectiveProfile,
      zoomProfile: zoomResolution.profile,
      priority: priority,
      userTrafficEnabled: navigationState.trafficEnabled,
    );

    // Evita recálculos/envios duplicados quando nada mudou
    if (!force && payload.cacheKey == _lastAppliedCacheKey) {
      return SkinRenderResult(
        status: SkinRenderStatus.skippedUnchanged,
        effectiveSkinId: effectiveSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
      );
    }

    final target = _target;
    if (target == null) {
      _lastAppliedCacheKey = payload.cacheKey;
      return SkinRenderResult(
        status: contrastFailed
            ? SkinRenderStatus.fallbackToStandard
            : SkinRenderStatus.unsupportedBySdk,
        effectiveSkinId: effectiveSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
        limitationNote: contrastFailed
            ? 'Contraste insuficiente na skin "${skin.name}". Fallback para Standard.'
            : 'Nenhum controlador de mapa anexado.',
      );
    }

    final caps = target.capabilities;

    // Respeita prioridade da UI nativa durante navegação ativa
    if (priority.isNavigating && !caps.supportsCustomStyleDuringNavigation) {
      if (caps.supportsTrafficToggle) {
        await target.setTrafficEnabled(priority.preserveTrafficLayer);
      }
      if (caps.supportsBuildingsToggle) {
        await target.setBuildingsEnabled(!priority.suppressDecorativeBuildings);
      }
      if (caps.supportsForceNightMode) {
        await target.applyNavigationNightMode(
          priority.preferAutoNightMode ? null : brightness,
        );
      }
      _lastAppliedCacheKey = payload.cacheKey;
      _applyCount++;
      return SkinRenderResult(
        status: SkinRenderStatus.keptNativeDuringNavigation,
        effectiveSkinId: effectiveSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
        limitationNote:
            'Estilo JSON personalizado mantido no modo nativo durante navegação ativa para preservar legibilidade de rota, manobra e alertas.',
      );
    }

    if (!caps.supportsJsonMapStyle) {
      if (caps.supportsColorScheme) {
        await target.applyColorScheme(brightness);
      }
      if (caps.supportsTrafficToggle) {
        await target.setTrafficEnabled(payload.enableTraffic);
      }
      _lastAppliedCacheKey = payload.cacheKey;
      _applyCount++;
      return SkinRenderResult(
        status: SkinRenderStatus.unsupportedBySdk,
        effectiveSkinId: _fallbackSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
        limitationNote:
            'Renderizador atual não suporta setMapStyle JSON; aplicado apenas tema claro/escuro nativo.',
      );
    }

    try {
      await target.applyMapStyleJson(payload.styleJson);
      if (caps.supportsColorScheme) {
        await target.applyColorScheme(brightness);
      }
      if (caps.supportsBuildingsToggle) {
        await target.setBuildingsEnabled(payload.enable3dBuildings);
      }
      if (caps.supportsTrafficToggle) {
        await target.setTrafficEnabled(payload.enableTraffic);
      }
      _lastAppliedCacheKey = payload.cacheKey;
      _applyCount++;

      return SkinRenderResult(
        status: contrastFailed
            ? SkinRenderStatus.fallbackToStandard
            : SkinRenderStatus.applied,
        effectiveSkinId: effectiveSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
        limitationNote: contrastFailed
            ? 'Contraste insuficiente em "${skin.name}"; aplicado fallback Standard.'
            : null,
      );
    } on MapStyleApplicationException catch (error) {
      // Rollback seguro para estilo nativo padrão (null)
      await target.applyMapStyleJson(null);
      _lastAppliedCacheKey = null;
      _applyCount++;
      return SkinRenderResult(
        status: SkinRenderStatus.fallbackToStandard,
        effectiveSkinId: _fallbackSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
        limitationNote:
            'Falha ao aplicar estilo no SDK (${error.message}). Restaurado estilo padrão.',
      );
    } catch (error) {
      await target.applyMapStyleJson(null);
      _lastAppliedCacheKey = null;
      _applyCount++;
      return SkinRenderResult(
        status: SkinRenderStatus.fallbackToStandard,
        effectiveSkinId: _fallbackSkin.id,
        zoomBand: zoomResolution.band,
        priorityDecision: priority,
        payload: payload,
        contrastReport: report,
        limitationNote:
            'Erro inesperado ao aplicar estilo ($error). Restaurado estilo padrão.',
      );
    }
  }
}
