import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum MapSkinCategory {
  conventional('Cartográfico Clássico'),
  urbanNight('Urbano Noturno'),
  retroSynth('Retrô Futurista'),
  cyberTech('Tecnológico Escuro'),
  industrialHarbor('Metrópole Portuária'),
  coastalRetro('Litoral Retrô'),
  regionalOverland('Regional Extenso'),
  coldMetropolis('Metrópole Fria'),
  sunnyCoast('Litoral Ensolarado'),
  tropicalModern('Tropical Contemporâneo'),
  frontierParchment('Cartografia Histórica'),
  crtTerminal('Terminal Tático CRT'),
  midnightTuner('Noturno Blueprint'),
  industrialPursuit('Perseguição Industrial');

  const MapSkinCategory(this.label);

  final String label;
}

/// Agrupamento lógico de catálogo para exibição separada na galeria.
enum MapSkinCollection {
  core('Estilos Base'),
  openWorld('Open World Collection');

  const MapSkinCollection(this.label);

  final String label;
}

/// Composição geográfica própria usada no preview vetorial offline de cada skin.
enum MapPreviewLayout {
  classic,
  sunsetCauseway,
  slateHarbor,
  obsidianGrid,
  azureKeys,
  frontierLedger,
  phosphorWastes,
  midnightDrift,
  amberPursuit,
}

/// Especificação de cores cartográficas e contraste de uma skin em um modo (dia/noite).
class SkinPaletteSpec extends Equatable {
  const SkinPaletteSpec({
    required this.background,
    required this.cityBlock,
    required this.park,
    required this.water,
    required this.secondaryStreet,
    required this.primaryAvenue,
    required this.avenueCasing,
    required this.routeStroke,
    required this.routeCasing,
    required this.locationMarkerFill,
    required this.locationMarkerHalo,
    required this.gridAccent,
    required this.cardSurface,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    this.terrainAccent,
    this.sandOrBeach,
    this.ridgeOrHill,
    this.wetland,
    this.structureAccent,
  });

  final Color background;
  final Color cityBlock;
  final Color park;
  final Color water;
  final Color secondaryStreet;
  final Color primaryAvenue;
  final Color avenueCasing;
  final Color routeStroke;
  final Color routeCasing;
  final Color locationMarkerFill;
  final Color locationMarkerHalo;
  final Color gridAccent;
  final Color cardSurface;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color? terrainAccent;
  final Color? sandOrBeach;
  final Color? ridgeOrHill;
  final Color? wetland;
  final Color? structureAccent;

  static double contrastRatio(Color foreground, Color background) {
    final l1 = foreground.computeLuminance();
    final l2 = background.computeLuminance();
    final brighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (brighter + 0.05) / (darker + 0.05);
  }

  /// Garante legibilidade mínima para textos do card (>= 4.5:1),
  /// destaque da rota ilustrativa sobre o mapa (>= 3.0:1) e marcador visível (>= 3.0:1).
  bool hasMinimumContrast() {
    final textContrast = contrastRatio(textPrimary, cardSurface);
    final routeVsGround = contrastRatio(routeStroke, background);
    final avenueVsGround = contrastRatio(primaryAvenue, background);
    final markerVsHalo = contrastRatio(locationMarkerFill, locationMarkerHalo);
    return textContrast >= 4.5 &&
        routeVsGround >= 3.0 &&
        avenueVsGround >= 2.2 &&
        markerVsHalo >= 3.0;
  }

  @override
  List<Object?> get props => <Object?>[
        background,
        cityBlock,
        park,
        water,
        secondaryStreet,
        primaryAvenue,
        avenueCasing,
        routeStroke,
        routeCasing,
        locationMarkerFill,
        locationMarkerHalo,
        gridAccent,
        cardSurface,
        cardBorder,
        textPrimary,
        textSecondary,
        accent,
        terrainAccent,
        sandOrBeach,
        ridgeOrHill,
        wetland,
        structureAccent,
      ];
}

/// Par diurno e noturno de aparência visual da skin.
class SkinAppearanceSpec extends Equatable {
  const SkinAppearanceSpec({
    required this.day,
    required this.night,
  });

  final SkinPaletteSpec day;
  final SkinPaletteSpec night;

  SkinPaletteSpec forBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? night : day;
  }

  @override
  List<Object?> get props => <Object?>[day, night];
}

/// Modelo de domínio independente para skins visuais do mapa.
class MapSkin extends Equatable {
  const MapSkin({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.appearance,
    this.collection = MapSkinCollection.core,
    this.previewLayout = MapPreviewLayout.classic,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String description;
  final MapSkinCategory category;
  final SkinAppearanceSpec appearance;
  final MapSkinCollection collection;
  final MapPreviewLayout previewLayout;
  final bool isDefault;

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        description,
        category,
        appearance,
        collection,
        previewLayout,
        isDefault,
      ];
}
