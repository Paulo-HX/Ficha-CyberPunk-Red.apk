import 'package:equatable/equatable.dart';

import 'skin_profile.dart';

/// Ajustes visuais por faixa de zoom. Não altera escala geográfica nem coordenadas.
class ZoomStyleProfile extends Equatable {
  const ZoomStyleProfile({
    required this.band,
    required this.localRoadVisibility,
    required this.localRoadLabels,
    required this.arterialLabels,
    required this.poiVisibility,
    required this.showBuildings,
    required this.borderWeightScale,
    required this.highwayWeightScale,
  });

  final ZoomBand band;
  final MapElementVisibility localRoadVisibility;
  final MapElementVisibility localRoadLabels;
  final MapElementVisibility arterialLabels;
  final MapElementVisibility poiVisibility;
  final bool showBuildings;
  final double borderWeightScale;
  final double highwayWeightScale;

  static ZoomStyleProfile forBand(ZoomBand band) {
    return switch (band) {
      ZoomBand.overview => const ZoomStyleProfile(
          band: ZoomBand.overview,
          localRoadVisibility: MapElementVisibility.off,
          localRoadLabels: MapElementVisibility.off,
          arterialLabels: MapElementVisibility.off,
          poiVisibility: MapElementVisibility.off,
          showBuildings: false,
          borderWeightScale: 1.25,
          highwayWeightScale: 1.2,
        ),
      ZoomBand.regional => const ZoomStyleProfile(
          band: ZoomBand.regional,
          localRoadVisibility: MapElementVisibility.simplified,
          localRoadLabels: MapElementVisibility.off,
          arterialLabels: MapElementVisibility.simplified,
          poiVisibility: MapElementVisibility.off,
          showBuildings: false,
          borderWeightScale: 1.0,
          highwayWeightScale: 1.1,
        ),
      ZoomBand.urban => const ZoomStyleProfile(
          band: ZoomBand.urban,
          localRoadVisibility: MapElementVisibility.on,
          localRoadLabels: MapElementVisibility.off,
          arterialLabels: MapElementVisibility.on,
          poiVisibility: MapElementVisibility.simplified,
          showBuildings: true,
          borderWeightScale: 0.9,
          highwayWeightScale: 1.0,
        ),
      ZoomBand.street => const ZoomStyleProfile(
          band: ZoomBand.street,
          localRoadVisibility: MapElementVisibility.on,
          localRoadLabels: MapElementVisibility.on,
          arterialLabels: MapElementVisibility.on,
          poiVisibility: MapElementVisibility.on,
          showBuildings: true,
          borderWeightScale: 0.85,
          highwayWeightScale: 1.05,
        ),
    };
  }

  @override
  List<Object?> get props => <Object?>[
        band,
        localRoadVisibility,
        localRoadLabels,
        arterialLabels,
        poiVisibility,
        showBuildings,
        borderWeightScale,
        highwayWeightScale,
      ];
}

class ZoomBandResolution extends Equatable {
  const ZoomBandResolution({
    required this.band,
    required this.profile,
    required this.changed,
  });

  final ZoomBand band;
  final ZoomStyleProfile profile;
  final bool changed;

  @override
  List<Object?> get props => <Object?>[band, profile, changed];
}

/// Controla transições discretas de faixa de zoom com histerese para evitar
/// recálculos contínuos e piscadas visuais durante pinça/movimento da câmera.
class ZoomStyleController {
  ZoomStyleController({
    this.hysteresisMargin = 0.35,
    ZoomBand initialBand = ZoomBand.urban,
  }) : _currentBand = initialBand;

  final double hysteresisMargin;
  ZoomBand _currentBand;

  ZoomBand get currentBand => _currentBand;
  ZoomStyleProfile get currentProfile => ZoomStyleProfile.forBand(_currentBand);

  ZoomBandResolution resolve(double zoom) {
    final safeZoom = zoom.clamp(0.0, 24.0).toDouble();
    final nextBand = _resolveWithHysteresis(safeZoom, _currentBand);
    final changed = nextBand != _currentBand;
    _currentBand = nextBand;
    return ZoomBandResolution(
      band: nextBand,
      profile: ZoomStyleProfile.forBand(nextBand),
      changed: changed,
    );
  }

  void reset({ZoomBand band = ZoomBand.urban}) {
    _currentBand = band;
  }

  ZoomBand _resolveWithHysteresis(double zoom, ZoomBand current) {
    // Mantém a faixa atual enquanto o zoom estiver dentro da margem de histerese.
    final lowerBound =
        current == ZoomBand.overview ? 0.0 : current.minZoom - hysteresisMargin;
    final upperBound =
        current == ZoomBand.street ? 24.0 : current.maxZoom + hysteresisMargin;

    if (zoom >= lowerBound && zoom <= upperBound) {
      return current;
    }

    if (zoom < ZoomBand.regional.minZoom) return ZoomBand.overview;
    if (zoom < ZoomBand.urban.minZoom) return ZoomBand.regional;
    if (zoom < ZoomBand.street.minZoom) return ZoomBand.urban;
    return ZoomBand.street;
  }
}
