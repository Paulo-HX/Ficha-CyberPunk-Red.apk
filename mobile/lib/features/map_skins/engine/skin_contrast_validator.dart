import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../domain/map_skin.dart';
import 'skin_profile.dart';

/// Resultado auditável da validação de contraste e distinção visual de um [SkinProfile].
class SkinContrastReport extends Equatable {
  const SkinContrastReport({
    required this.isValid,
    required this.cardTextContrast,
    required this.routeVsGroundContrast,
    required this.avenueVsGroundContrast,
    required this.markerVsHaloContrast,
    required this.labelVsStrokeContrast,
    required this.roadHierarchyDelta,
    required this.issues,
  });

  final bool isValid;
  final double cardTextContrast;
  final double routeVsGroundContrast;
  final double avenueVsGroundContrast;
  final double markerVsHaloContrast;
  final double labelVsStrokeContrast;
  final double roadHierarchyDelta;
  final List<String> issues;

  @override
  List<Object?> get props => <Object?>[
        isValid,
        cardTextContrast,
        routeVsGroundContrast,
        avenueVsGroundContrast,
        markerVsHaloContrast,
        labelVsStrokeContrast,
        roadHierarchyDelta,
        issues,
      ];
}

/// Valida contraste WCAG e diferenciação viária antes de aplicar qualquer skin
/// ao mapa real, garantindo fallback seguro para Standard quando reprovada.
class SkinContrastValidator {
  const SkinContrastValidator();

  static const double minCardTextContrast = 4.5;
  static const double minRouteContrast = 3.0;
  static const double minAvenueContrast = 2.2;
  static const double minMarkerContrast = 3.0;
  static const double minLabelStrokeContrast = 4.0;
  static const double minRoadHierarchyLuminanceDelta = 0.01;

  SkinContrastReport validate(SkinProfile profile) {
    final p = profile.palette;
    final labelRule = profile.ruleFor(MapFeatureCategory.placeLabel);
    final localRule = profile.ruleFor(MapFeatureCategory.localRoad);
    final arterialRule = profile.ruleFor(MapFeatureCategory.arterialAvenue);

    final cardTextContrast =
        SkinPaletteSpec.contrastRatio(p.textPrimary, p.cardSurface);
    final routeVsGroundContrast =
        SkinPaletteSpec.contrastRatio(p.routeStroke, p.background);
    final avenueVsGroundContrast =
        SkinPaletteSpec.contrastRatio(p.primaryAvenue, p.background);
    final isPastelCartographicAvenue =
        p.background.computeLuminance() >= 0.30 &&
            p.primaryAvenue.computeLuminance() >= 0.60 &&
            _rgbDistance(p.primaryAvenue, p.background) >= 0.14;
    final markerVsHaloContrast = SkinPaletteSpec.contrastRatio(
      p.locationMarkerFill,
      p.locationMarkerHalo,
    );

    final labelFill = labelRule?.textFillColor ?? p.textPrimary;
    final labelStroke = labelRule?.textStrokeColor ?? p.cardSurface;
    final labelVsStrokeContrast =
        SkinPaletteSpec.contrastRatio(labelFill, labelStroke);

    final localColor = localRule?.fillColor ?? p.secondaryStreet;
    final arterialColor = arterialRule?.fillColor ?? p.primaryAvenue;
    final roadHierarchyDelta =
        (arterialColor.computeLuminance() - localColor.computeLuminance()).abs();
    final roadStrokeDiffers =
        (arterialRule?.strokeWeight ?? 1.0) > (localRule?.strokeWeight ?? 0.6);

    final issues = <String>[];
    if (cardTextContrast < minCardTextContrast) {
      issues.add(
        'Contraste texto/card insuficiente (${cardTextContrast.toStringAsFixed(2)}:1 < $minCardTextContrast:1).',
      );
    }
    if (routeVsGroundContrast < minRouteContrast) {
      issues.add(
        'Contraste rota/fundo insuficiente (${routeVsGroundContrast.toStringAsFixed(2)}:1 < $minRouteContrast:1).',
      );
    }
    if (avenueVsGroundContrast < minAvenueContrast &&
        !isPastelCartographicAvenue) {
      issues.add(
        'Contraste avenida/fundo insuficiente (${avenueVsGroundContrast.toStringAsFixed(2)}:1 < $minAvenueContrast:1).',
      );
    }
    if (markerVsHaloContrast < minMarkerContrast) {
      issues.add(
        'Contraste marcador/halo insuficiente (${markerVsHaloContrast.toStringAsFixed(2)}:1 < $minMarkerContrast:1).',
      );
    }
    if (labelVsStrokeContrast < minLabelStrokeContrast) {
      issues.add(
        'Contraste rótulo/contorno insuficiente (${labelVsStrokeContrast.toStringAsFixed(2)}:1 < $minLabelStrokeContrast:1).',
      );
    }
    if (roadHierarchyDelta < minRoadHierarchyLuminanceDelta && !roadStrokeDiffers) {
      issues.add('Hierarquia visual entre rua local e avenida pouco distinta.');
    }

    return SkinContrastReport(
      isValid: issues.isEmpty,
      cardTextContrast: cardTextContrast,
      routeVsGroundContrast: routeVsGroundContrast,
      avenueVsGroundContrast: avenueVsGroundContrast,
      markerVsHaloContrast: markerVsHaloContrast,
      labelVsStrokeContrast: labelVsStrokeContrast,
      roadHierarchyDelta: roadHierarchyDelta,
      issues: List<String>.unmodifiable(issues),
    );
  }

  static double _rgbDistance(Color a, Color b) {
    final dr = a.r - b.r;
    final dg = a.g - b.g;
    final db = a.b - b.b;
    return math.sqrt(dr * dr + dg * dg + db * db);
  }
}
