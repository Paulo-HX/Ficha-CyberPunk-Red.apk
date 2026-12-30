import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'navigation_priority_controller.dart';
import 'skin_profile.dart';
import 'zoom_style_controller.dart';

/// Resultado compilado pronto para envio ao renderizador do SDK.
class MappedStylePayload extends Equatable {
  const MappedStylePayload({
    required this.cacheKey,
    required this.styleJson,
    required this.ruleCount,
    required this.enable3dBuildings,
    required this.enableTraffic,
    required this.usesNativeDefault,
    required this.mappedCategories,
  });

  final String cacheKey;

  /// String JSON compacta compatível com `GoogleMapViewController.setMapStyle`.
  /// Quando `null`, restaura o estilo nativo padrão do Google Maps.
  final String? styleJson;
  final int ruleCount;
  final bool enable3dBuildings;
  final bool enableTraffic;
  final bool usesNativeDefault;
  final List<MapFeatureCategory> mappedCategories;

  @override
  List<Object?> get props => <Object?>[
        cacheKey,
        styleJson,
        ruleCount,
        enable3dBuildings,
        enableTraffic,
        usesNativeDefault,
        mappedCategories,
      ];
}

/// Compila [SkinProfile] + [ZoomStyleProfile] + [NavigationPriorityDecision]
/// em um payload JSON compacto (<= 28 regras) com somente propriedades suportadas
/// pelo Google Maps Platform. Não faz chamadas de rede nem inventa geometria.
class MapFeatureMapper {
  const MapFeatureMapper();

  static const int maxRecommendedRules = 28;

  MappedStylePayload map({
    required SkinProfile profile,
    required ZoomStyleProfile zoomProfile,
    required NavigationPriorityDecision priority,
    required bool userTrafficEnabled,
  }) {
    final enableTraffic =
        priority.isNavigating ? priority.preserveTrafficLayer : userTrafficEnabled;
    final enableBuildings = !priority.suppressDecorativeBuildings &&
        zoomProfile.showBuildings &&
        profile.enable3dBuildingsWhenIdle;

    final cacheKey = <String>[
      profile.skinId,
      profile.brightness.name,
      zoomProfile.band.id,
      priority.isNavigating ? 'nav' : 'idle',
      enableTraffic ? 't1' : 't0',
      enableBuildings ? 'b1' : 'b0',
    ].join('|');

    if (profile.usesNativeDefaultStyle && !priority.isNavigating) {
      return MappedStylePayload(
        cacheKey: cacheKey,
        styleJson: null,
        ruleCount: 0,
        enable3dBuildings: enableBuildings,
        enableTraffic: enableTraffic,
        usesNativeDefault: true,
        mappedCategories: const <MapFeatureCategory>[],
      );
    }

    final rules = <Map<String, Object?>>[];
    final mappedCategories = <MapFeatureCategory>[];

    void addRule({
      String? featureType,
      String? elementType,
      required List<Map<String, Object?>> stylers,
      MapFeatureCategory? category,
    }) {
      if (rules.length >= maxRecommendedRules) return;
      final rule = <String, Object?>{
        if (featureType != null) 'featureType': featureType,
        if (elementType != null) 'elementType': elementType,
        'stylers': stylers,
      };
      rules.add(rule);
      if (category != null && !mappedCategories.contains(category)) {
        mappedCategories.add(category);
      }
    }

    // 1. Base urbana / terreno / rótulos globais
    final urban = profile.ruleFor(MapFeatureCategory.urbanArea);
    final placeLabel = profile.ruleFor(MapFeatureCategory.placeLabel);
    final natural = profile.ruleFor(MapFeatureCategory.land);
    final park = profile.ruleFor(MapFeatureCategory.parkVegetation);
    final building = profile.ruleFor(MapFeatureCategory.building);
    final water = profile.ruleFor(MapFeatureCategory.water);
    final localRoad = profile.ruleFor(MapFeatureCategory.localRoad);
    final arterial = profile.ruleFor(MapFeatureCategory.arterialAvenue);
    final highway = profile.ruleFor(MapFeatureCategory.highway);
    final borderCountry = profile.ruleFor(MapFeatureCategory.borderCountry);
    final borderProvince = profile.ruleFor(MapFeatureCategory.borderProvince);
    final poi = profile.ruleFor(MapFeatureCategory.pointOfInterest);
    final transit = profile.ruleFor(MapFeatureCategory.transit);

    if (urban?.fillColor != null) {
      addRule(
        elementType: 'geometry',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(urban!.fillColor!)},
        ],
        category: MapFeatureCategory.urbanArea,
      );
    }

    if (placeLabel?.textFillColor != null) {
      addRule(
        elementType: 'labels.text.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(placeLabel!.textFillColor!)},
        ],
        category: MapFeatureCategory.placeLabel,
      );
    }

    if (placeLabel?.textStrokeColor != null) {
      addRule(
        elementType: 'labels.text.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(placeLabel!.textStrokeColor!)},
          <String, Object?>{'weight': placeLabel.textStrokeWeight ?? 3.0},
        ],
        category: MapFeatureCategory.placeLabel,
      );
    }

    // 2. Fronteiras e limites (peso ajustado pela faixa de zoom)
    if (borderCountry?.strokeColor != null) {
      addRule(
        featureType: MapFeatureCategory.borderCountry.googleFeatureType,
        elementType: 'geometry.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(borderCountry!.strokeColor!)},
          <String, Object?>{
            'weight': _round1(
              (borderCountry.strokeWeight ?? 1.4) * zoomProfile.borderWeightScale,
            ),
          },
        ],
        category: MapFeatureCategory.borderCountry,
      );
    }

    if (borderProvince?.strokeColor != null) {
      addRule(
        featureType: MapFeatureCategory.borderProvince.googleFeatureType,
        elementType: 'geometry.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(borderProvince!.strokeColor!)},
          <String, Object?>{
            'weight': _round1(
              (borderProvince.strokeWeight ?? 0.9) * zoomProfile.borderWeightScale,
            ),
          },
        ],
        category: MapFeatureCategory.borderProvince,
      );
    }

    // 3. Edifícios, terreno natural e vegetação
    final isAzureKeys = profile.skinId == 'azure_keys';
    if (isAzureKeys && urban?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.urbanArea.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(urban!.fillColor!)},
        ],
        category: MapFeatureCategory.urbanArea,
      );
    }
    final buildingFeatureType = isAzureKeys
        ? 'landscape.man_made.building'
        : MapFeatureCategory.urbanArea.googleFeatureType;
    if (building?.fillColor != null) {
      addRule(
        featureType: buildingFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(building!.fillColor!)},
        ],
        category: MapFeatureCategory.building,
      );
    }
    if (building?.strokeColor != null) {
      addRule(
        featureType: buildingFeatureType,
        elementType: 'geometry.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(building!.strokeColor!)},
          <String, Object?>{'weight': _round1(building!.strokeWeight ?? 0.8)},
        ],
        category: MapFeatureCategory.building,
      );
    }

    if (natural?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.land.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(natural!.fillColor!)},
        ],
        category: MapFeatureCategory.land,
      );
    }

    if (park?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.parkVegetation.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(park!.fillColor!)},
        ],
        category: MapFeatureCategory.parkVegetation,
      );
    }

    // 4. Hierarquia viária (durante navegação, vias trafegáveis NUNCA são ocultadas)
    final isSunsetCauseway = profile.skinId == 'sunset_causeway';
    final effectiveLocalRoadVis =
        (priority.forceAllDrivableRoadsVisible ||
                (isSunsetCauseway &&
                    (zoomProfile.band == ZoomBand.urban ||
                        zoomProfile.band == ZoomBand.street)))
            ? MapElementVisibility.on
            : zoomProfile.localRoadVisibility;

    if (isSunsetCauseway && localRoad?.fillColor != null) {
      addRule(
        featureType: 'road',
        elementType: 'geometry',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(localRoad!.fillColor!)},
          <String, Object?>{'visibility': 'on'},
        ],
        category: MapFeatureCategory.localRoad,
      );
    }

    if (localRoad?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.localRoad.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(localRoad!.fillColor!)},
          if (effectiveLocalRoadVis != MapElementVisibility.on ||
              isSunsetCauseway)
            <String, Object?>{'visibility': effectiveLocalRoadVis.jsonValue},
        ],
        category: MapFeatureCategory.localRoad,
      );
    }
    if (!isSunsetCauseway &&
        localRoad?.strokeColor != null &&
        effectiveLocalRoadVis == MapElementVisibility.on) {
      addRule(
        featureType: MapFeatureCategory.localRoad.googleFeatureType,
        elementType: 'geometry.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(localRoad!.strokeColor!)},
        ],
        category: MapFeatureCategory.localRoad,
      );
    }

    if (arterial?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.arterialAvenue.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(arterial!.fillColor!)},
        ],
        category: MapFeatureCategory.arterialAvenue,
      );
    }
    if (arterial?.strokeColor != null) {
      addRule(
        featureType: MapFeatureCategory.arterialAvenue.googleFeatureType,
        elementType: 'geometry.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(arterial!.strokeColor!)},
        ],
        category: MapFeatureCategory.arterialAvenue,
      );
    }

    if (highway?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.highway.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(highway!.fillColor!)},
        ],
        category: MapFeatureCategory.highway,
      );
    }
    if (highway?.strokeColor != null) {
      addRule(
        featureType: MapFeatureCategory.highway.googleFeatureType,
        elementType: 'geometry.stroke',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(highway!.strokeColor!)},
          <String, Object?>{
            'weight': _round1(
              (highway.strokeWeight ?? 1.5) * zoomProfile.highwayWeightScale,
            ),
          },
        ],
        category: MapFeatureCategory.highway,
      );
    }

    // 5. Água e rótulos hídricos
    if (water?.fillColor != null) {
      addRule(
        featureType: MapFeatureCategory.water.googleFeatureType,
        elementType: 'geometry.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(water!.fillColor!)},
        ],
        category: MapFeatureCategory.water,
      );
    }
    if (water?.textFillColor != null) {
      addRule(
        featureType: MapFeatureCategory.water.googleFeatureType,
        elementType: 'labels.text.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(water!.textFillColor!)},
        ],
        category: MapFeatureCategory.water,
      );
    }

    // 6. Rótulos de ruas locais (ocultados quando afastado ou durante navegação densa)
    if (zoomProfile.localRoadLabels == MapElementVisibility.off ||
        priority.isNavigating) {
      addRule(
        featureType: MapFeatureCategory.localRoad.googleFeatureType,
        elementType: 'labels',
        stylers: const <Map<String, Object?>>[
          <String, Object?>{'visibility': 'off'},
        ],
        category: MapFeatureCategory.localRoad,
      );
    }

    // 7. Pontos de interesse (sempre preservando clareza na navegação)
    final effectivePoiVisibility = priority.suppressDecorativePoiLabels ||
            !profile.showPoiByDefault
        ? MapElementVisibility.off
        : zoomProfile.poiVisibility;
    if (effectivePoiVisibility == MapElementVisibility.off) {
      addRule(
        featureType: 'poi.business',
        stylers: const <Map<String, Object?>>[
          <String, Object?>{'visibility': 'off'},
        ],
        category: MapFeatureCategory.pointOfInterest,
      );
      addRule(
        featureType: MapFeatureCategory.pointOfInterest.googleFeatureType,
        elementType: 'labels',
        stylers: const <Map<String, Object?>>[
          <String, Object?>{'visibility': 'off'},
        ],
        category: MapFeatureCategory.pointOfInterest,
      );
    } else if (poi?.textFillColor != null) {
      addRule(
        featureType: MapFeatureCategory.pointOfInterest.googleFeatureType,
        elementType: 'labels.text.fill',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(poi!.textFillColor!)},
        ],
        category: MapFeatureCategory.pointOfInterest,
      );
    }

    // 8. Transporte público (somente quando habilitado pela skin)
    if (profile.showTransitByDefault && transit?.strokeColor != null) {
      addRule(
        featureType: MapFeatureCategory.transit.googleFeatureType,
        elementType: 'geometry',
        stylers: <Map<String, Object?>>[
          <String, Object?>{'color': _toHex(transit!.strokeColor!)},
          <String, Object?>{'weight': transit.strokeWeight ?? 1.2},
        ],
        category: MapFeatureCategory.transit,
      );
    } else if (!profile.showTransitByDefault) {
      addRule(
        featureType: 'transit',
        stylers: const <Map<String, Object?>>[
          <String, Object?>{'visibility': 'off'},
        ],
        category: MapFeatureCategory.transit,
      );
    }

    return MappedStylePayload(
      cacheKey: cacheKey,
      styleJson: jsonEncode(rules),
      ruleCount: rules.length,
      enable3dBuildings: enableBuildings,
      enableTraffic: enableTraffic,
      usesNativeDefault: false,
      mappedCategories: List<MapFeatureCategory>.unmodifiable(mappedCategories),
    );
  }

  static String _toHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static double _round1(double value) => (value * 10).round() / 10.0;
}
