import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../domain/map_skin.dart';

/// Categorias cartográficas reais mapeáveis para estilos JSON do Google Maps Platform.
enum MapFeatureCategory {
  water('water', 'Água e oceanos'),
  land('landscape.natural', 'Terrenos naturais'),
  urbanArea('landscape.man_made', 'Áreas urbanas'),
  parkVegetation('poi.park', 'Parques e vegetação'),
  localRoad('road.local', 'Ruas locais'),
  arterialAvenue('road.arterial', 'Avenidas'),
  highway('road.highway', 'Rodovias'),
  building('landscape.man_made', 'Edifícios'),
  borderCountry('administrative.country', 'Fronteiras de país'),
  borderProvince('administrative.province', 'Limites estaduais/regionais'),
  placeLabel('all', 'Textos e nomes de locais'),
  pointOfInterest('poi', 'Pontos de interesse'),
  transit('transit.line', 'Transporte público');

  const MapFeatureCategory(this.googleFeatureType, this.label);

  final String googleFeatureType;
  final String label;
}

/// Visibilidade suportada pelo JSON de estilização do Google Maps.
enum MapElementVisibility {
  on('on'),
  simplified('simplified'),
  off('off');

  const MapElementVisibility(this.jsonValue);

  final String jsonValue;
}

/// Faixas discretas de zoom usadas para ajustar densidade e distinção viária
/// sem recalcular estilos continuamente nem alterar a escala geográfica.
enum ZoomBand {
  overview('overview', 'Visão geral', 0.0, 10.5),
  regional('regional', 'Regional', 10.5, 13.5),
  urban('urban', 'Urbano', 13.5, 16.0),
  street('street', 'Nível de rua', 16.0, 24.0);

  const ZoomBand(this.id, this.label, this.minZoom, this.maxZoom);

  final String id;
  final String label;
  final double minZoom;
  final double maxZoom;
}

/// Regra imutável para um elemento cartográfico com apenas propriedades
/// efetivamente suportadas pelo renderizador JSON do SDK.
class MapFeatureRule extends Equatable {
  const MapFeatureRule({
    required this.category,
    this.fillColor,
    this.strokeColor,
    this.strokeWeight,
    this.visibility = MapElementVisibility.on,
    this.labelVisibility,
    this.textFillColor,
    this.textStrokeColor,
    this.textStrokeWeight,
  });

  final MapFeatureCategory category;
  final Color? fillColor;
  final Color? strokeColor;
  final double? strokeWeight;
  final MapElementVisibility visibility;
  final MapElementVisibility? labelVisibility;
  final Color? textFillColor;
  final Color? textStrokeColor;
  final double? textStrokeWeight;

  MapFeatureRule copyWith({
    Color? fillColor,
    Color? strokeColor,
    double? strokeWeight,
    MapElementVisibility? visibility,
    MapElementVisibility? labelVisibility,
    Color? textFillColor,
    Color? textStrokeColor,
    double? textStrokeWeight,
  }) {
    return MapFeatureRule(
      category: category,
      fillColor: fillColor ?? this.fillColor,
      strokeColor: strokeColor ?? this.strokeColor,
      strokeWeight: strokeWeight ?? this.strokeWeight,
      visibility: visibility ?? this.visibility,
      labelVisibility: labelVisibility ?? this.labelVisibility,
      textFillColor: textFillColor ?? this.textFillColor,
      textStrokeColor: textStrokeColor ?? this.textStrokeColor,
      textStrokeWeight: textStrokeWeight ?? this.textStrokeWeight,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        category,
        fillColor,
        strokeColor,
        strokeWeight,
        visibility,
        labelVisibility,
        textFillColor,
        textStrokeColor,
        textStrokeWeight,
      ];
}

/// Especificação compartilhada de aparência usada simultaneamente pelo
/// preview vetorial ([MapSkinPreview]) e pelo gerador de estilos do mapa real
/// ([MapFeatureMapper]). Não promete igualdade geométrica entre ambos.
class SkinProfile extends Equatable {
  const SkinProfile({
    required this.skinId,
    required this.skinName,
    required this.brightness,
    required this.usesNativeDefaultStyle,
    required this.palette,
    required this.features,
    required this.enable3dBuildingsWhenIdle,
    required this.showTransitByDefault,
    required this.showPoiByDefault,
    this.recommendedNightMode,
  });

  /// Constrói o perfil de renderização a partir do modelo de domínio [MapSkin],
  /// preservando exatamente a mesma paleta, hierarquia e regras de contraste.
  factory SkinProfile.fromMapSkin(
    MapSkin skin, {
    required Brightness brightness,
  }) {
    final p = skin.appearance.forBrightness(brightness);
    final isDarkMap = p.background.computeLuminance() < 0.35;
    final labelStroke = isDarkMap
        ? _darken(p.background, 0.25)
        : _lighten(p.cityBlock, 0.20);
    final labelPrimary = isDarkMap
        ? const Color(0xFFEDF0F2)
        : const Color(0xFF14181A);
    final labelSecondary = isDarkMap
        ? _lighten(p.gridAccent, 0.35)
        : _darken(p.textSecondary, 0.08);
    final waterLabel = p.water.computeLuminance() < 0.32
        ? _lighten(p.water, 0.45)
        : _darken(p.water, 0.48);
    final isSunsetCauseway = skin.id == 'sunset_causeway';
    final isAzureKeys = skin.id == 'azure_keys';
    final naturalFill = isSunsetCauseway
        ? (p.terrainAccent ?? p.park)
        : (p.sandOrBeach ?? p.terrainAccent ?? p.background);
    final borderCountry =
        p.accent.computeLuminance() < 0.15 ? p.primaryAvenue : p.cardBorder;
    final borderProvince = p.gridAccent;

    final isStandardDay =
        skin.id == 'standard' && brightness == Brightness.light;
    final isStandard = skin.id == 'standard';

    return SkinProfile(
      skinId: skin.id,
      skinName: skin.name,
      brightness: brightness,
      usesNativeDefaultStyle: isStandardDay,
      palette: p,
      enable3dBuildingsWhenIdle: isStandard || skin.id == 'slate_harbor' || skin.id == 'amber_pursuit',
      showTransitByDefault:
          isStandard ||
          skin.id == 'slate_harbor' ||
          skin.id == 'urban_neon' ||
          skin.id == 'cyber_city' ||
          skin.id == 'frontier_ledger' ||
          skin.id == 'phosphor_wastes',
      showPoiByDefault: isStandard || skin.id == 'urban_neon' || skin.id == 'cyber_city',
      recommendedNightMode: brightness,
      features: <MapFeatureCategory, MapFeatureRule>{
        MapFeatureCategory.water: MapFeatureRule(
          category: MapFeatureCategory.water,
          fillColor: p.water,
          textFillColor: waterLabel,
        ),
        MapFeatureCategory.land: MapFeatureRule(
          category: MapFeatureCategory.land,
          fillColor: naturalFill,
        ),
        MapFeatureCategory.urbanArea: MapFeatureRule(
          category: MapFeatureCategory.urbanArea,
          fillColor: isAzureKeys ? const Color(0xFFF4F6FA) : p.background,
          strokeColor: isSunsetCauseway
              ? p.background
              : (isAzureKeys ? const Color(0xFFD5DCE4) : p.cityBlock),
          strokeWeight: isSunsetCauseway || isAzureKeys ? 0.9 : 0.8,
        ),
        MapFeatureCategory.parkVegetation: MapFeatureRule(
          category: MapFeatureCategory.parkVegetation,
          fillColor: p.park,
        ),
        MapFeatureCategory.localRoad: MapFeatureRule(
          category: MapFeatureCategory.localRoad,
          fillColor: p.secondaryStreet,
          strokeColor: isSunsetCauseway
              ? p.primaryAvenue
              : (isAzureKeys ? p.gridAccent : p.avenueCasing),
          strokeWeight: 0.6,
        ),
        MapFeatureCategory.arterialAvenue: MapFeatureRule(
          category: MapFeatureCategory.arterialAvenue,
          fillColor: p.primaryAvenue,
          strokeColor: isSunsetCauseway ? const Color(0xFF525652) : p.avenueCasing,
          strokeWeight: isSunsetCauseway ? 0.7 : 1.0,
        ),
        MapFeatureCategory.highway: MapFeatureRule(
          category: MapFeatureCategory.highway,
          fillColor: p.primaryAvenue,
          strokeColor: isSunsetCauseway ? p.background : p.avenueCasing,
          strokeWeight: isSunsetCauseway ? 0.9 : 1.5,
        ),
        MapFeatureCategory.building: MapFeatureRule(
          category: MapFeatureCategory.building,
          fillColor: isSunsetCauseway ? const Color(0xFFFFFFFF) : p.cityBlock,
          strokeColor: isSunsetCauseway
              ? p.background
              : (isAzureKeys ? const Color(0xFFFFFFFF) : p.gridAccent),
          strokeWeight: isSunsetCauseway || isAzureKeys ? 0.9 : 0.8,
        ),
        MapFeatureCategory.borderCountry: MapFeatureRule(
          category: MapFeatureCategory.borderCountry,
          strokeColor: borderCountry,
          strokeWeight: 1.4,
        ),
        MapFeatureCategory.borderProvince: MapFeatureRule(
          category: MapFeatureCategory.borderProvince,
          strokeColor: borderProvince,
          strokeWeight: 0.9,
        ),
        MapFeatureCategory.placeLabel: MapFeatureRule(
          category: MapFeatureCategory.placeLabel,
          textFillColor: labelPrimary,
          textStrokeColor: labelStroke,
          textStrokeWeight: 3.0,
        ),
        MapFeatureCategory.pointOfInterest: MapFeatureRule(
          category: MapFeatureCategory.pointOfInterest,
          textFillColor: labelSecondary,
          visibility: isStandard || skin.id == 'urban_neon' || skin.id == 'cyber_city'
              ? MapElementVisibility.on
              : MapElementVisibility.off,
        ),
        MapFeatureCategory.transit: MapFeatureRule(
          category: MapFeatureCategory.transit,
          strokeColor: p.structureAccent ?? p.gridAccent,
          strokeWeight: 1.2,
          visibility: isStandard ||
                  skin.id == 'slate_harbor' ||
                  skin.id == 'cyber_city' ||
                  skin.id == 'frontier_ledger' ||
                  skin.id == 'phosphor_wastes'
              ? MapElementVisibility.on
              : MapElementVisibility.off,
        ),
      },
    );
  }

  final String skinId;
  final String skinName;
  final Brightness brightness;
  final bool usesNativeDefaultStyle;
  final SkinPaletteSpec palette;
  final Map<MapFeatureCategory, MapFeatureRule> features;
  final bool enable3dBuildingsWhenIdle;
  final bool showTransitByDefault;
  final bool showPoiByDefault;
  final Brightness? recommendedNightMode;

  MapFeatureRule? ruleFor(MapFeatureCategory category) => features[category];

  static Color _lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  static Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  List<Object?> get props => <Object?>[
        skinId,
        skinName,
        brightness,
        usesNativeDefaultStyle,
        palette,
        features,
        enable3dBuildingsWhenIdle,
        showTransitByDefault,
        showPoiByDefault,
        recommendedNightMode,
      ];
}

/// Estado mínimo relevante para prioridade visual durante navegação ativa.
class NavigationVisualState extends Equatable {
  const NavigationVisualState({
    this.isNavigating = false,
    this.trafficEnabled = true,
    this.safetyAlertsEnabled = true,
    this.maneuverBannerVisible = false,
  });

  final bool isNavigating;
  final bool trafficEnabled;
  final bool safetyAlertsEnabled;
  final bool maneuverBannerVisible;

  @override
  List<Object?> get props => <Object?>[
        isNavigating,
        trafficEnabled,
        safetyAlertsEnabled,
        maneuverBannerVisible,
      ];
}
