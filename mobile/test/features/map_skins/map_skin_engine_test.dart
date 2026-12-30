import 'dart:convert';

import 'package:atlas_navigation/features/map_skins/data/builtin_map_skins.dart';
import 'package:atlas_navigation/features/map_skins/domain/map_skin.dart';
import 'package:atlas_navigation/features/map_skins/engine/map_skin_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMapStyleTarget implements MapStyleTarget {
  _FakeMapStyleTarget({
    this.capabilities = SdkStyleCapabilities.googleNavigationFlutter013,
    this.throwOnApply = false,
  });

  @override
  final SdkStyleCapabilities capabilities;
  final bool throwOnApply;

  final List<String?> appliedStyles = <String?>[];
  final List<Brightness> appliedColorSchemes = <Brightness>[];
  final List<Brightness?> appliedNightModes = <Brightness?>[];
  final List<bool> buildingsHistory = <bool>[];
  final List<bool> trafficHistory = <bool>[];

  @override
  Future<void> applyMapStyleJson(String? styleJson) async {
    if (throwOnApply && styleJson != null) {
      throw const MapStyleApplicationException('Malformed JSON mock');
    }
    appliedStyles.add(styleJson);
  }

  @override
  Future<void> applyColorScheme(Brightness brightness) async {
    appliedColorSchemes.add(brightness);
  }

  @override
  Future<void> applyNavigationNightMode(Brightness? forcedBrightness) async {
    appliedNightModes.add(forcedBrightness);
  }

  @override
  Future<void> setBuildingsEnabled(bool enabled) async {
    buildingsHistory.add(enabled);
  }

  @override
  Future<void> setTrafficEnabled(bool enabled) async {
    trafficHistory.add(enabled);
  }
}

void main() {
  group('SkinProfile & MapFeatureMapper', () {
    test('mapeia todos os elementos cartográficos solicitados com JSON compacto (<= 28 regras)', () {
      const mapper = MapFeatureMapper();
      final profile = SkinProfile.fromMapSkin(
        BuiltinMapSkins.sunsetCauseway,
        brightness: Brightness.light,
      );
      final priority = const NavigationPriorityController().evaluate(
        navigationState: const NavigationVisualState(),
        zoomBand: ZoomBand.urban,
      );
      final payload = mapper.map(
        profile: profile,
        zoomProfile: ZoomStyleProfile.forBand(ZoomBand.urban),
        priority: priority,
        userTrafficEnabled: false,
      );

      expect(payload.usesNativeDefault, isFalse);
      expect(payload.styleJson, isNotNull);
      expect(payload.ruleCount, lessThanOrEqualTo(MapFeatureMapper.maxRecommendedRules));
      expect(
        payload.mappedCategories,
        containsAll(<MapFeatureCategory>[
          MapFeatureCategory.water,
          MapFeatureCategory.land,
          MapFeatureCategory.urbanArea,
          MapFeatureCategory.parkVegetation,
          MapFeatureCategory.localRoad,
          MapFeatureCategory.arterialAvenue,
          MapFeatureCategory.highway,
          MapFeatureCategory.building,
          MapFeatureCategory.borderCountry,
          MapFeatureCategory.borderProvince,
          MapFeatureCategory.placeLabel,
          MapFeatureCategory.pointOfInterest,
        ]),
      );

      final decoded = jsonDecode(payload.styleJson!) as List<dynamic>;
      expect(decoded.length, payload.ruleCount);

      final manMadeFill = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'landscape.man_made' &&
            r['elementType'] == 'geometry.fill',
      );
      final manMadeStroke = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'landscape.man_made' &&
            r['elementType'] == 'geometry.stroke',
      );
      final parkRule = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'poi.park' &&
            r['elementType'] == 'geometry.fill',
      );
      expect((manMadeFill['stylers'] as List<dynamic>).first['color'], '#FFFFFF');
      expect((manMadeStroke['stylers'] as List<dynamic>).first['color'], '#9B9C9B');
      expect((parkRule['stylers'] as List<dynamic>).first['color'], '#6B8641');

      final baseRoadRule = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'road' && r['elementType'] == 'geometry',
      );
      final baseRoadStylers =
          (baseRoadRule['stylers'] as List<dynamic>).cast<Map<String, dynamic>>();
      expect(
        baseRoadStylers.any((Map<String, dynamic> s) => s['visibility'] == 'on'),
        isTrue,
      );
    });

    test('Azure Keys aplica calçadas brancas (#F4F6FA), construções azuis (#8AA4CA), contornos brancos (#FFFFFF), avenidas amarelas (#E3E9BE) e verde costeiro (#A4D484)', () {
      const mapper = MapFeatureMapper();
      final profile = SkinProfile.fromMapSkin(
        BuiltinMapSkins.azureKeys,
        brightness: Brightness.light,
      );
      final priority = const NavigationPriorityController().evaluate(
        navigationState: const NavigationVisualState(),
        zoomBand: ZoomBand.urban,
      );
      final payload = mapper.map(
        profile: profile,
        zoomProfile: ZoomStyleProfile.forBand(ZoomBand.urban),
        priority: priority,
        userTrafficEnabled: false,
      );
      expect(payload.styleJson, contains('#A4D484'));
      expect(payload.styleJson, contains('#8AA4CA'));
      expect(payload.styleJson, contains('#FFFFFF'));
      expect(payload.styleJson, contains('#F4F6FA'));
      expect(payload.styleJson, contains('#E3E9BE'));
      expect(payload.styleJson, isNot(contains('#DDDC87')));

      final decoded = jsonDecode(payload.styleJson!) as List<dynamic>;
      final sidewalkFill = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'landscape.man_made' &&
            r['elementType'] == 'geometry.fill',
      );
      final buildingFill = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'landscape.man_made.building' &&
            r['elementType'] == 'geometry.fill',
      );
      final buildingStroke = decoded.cast<Map<String, dynamic>>().firstWhere(
        (Map<String, dynamic> r) =>
            r['featureType'] == 'landscape.man_made.building' &&
            r['elementType'] == 'geometry.stroke',
      );
      expect((sidewalkFill['stylers'] as List<dynamic>).first['color'], '#F4F6FA');
      expect((buildingFill['stylers'] as List<dynamic>).first['color'], '#8AA4CA');
      expect((buildingStroke['stylers'] as List<dynamic>).first['color'], '#FFFFFF');
    });

    test('Standard no modo diurno retorna styleJson null para restaurar padrão nativo', () {
      const mapper = MapFeatureMapper();
      final profile = SkinProfile.fromMapSkin(
        BuiltinMapSkins.standard,
        brightness: Brightness.light,
      );
      final priority = const NavigationPriorityController().evaluate(
        navigationState: const NavigationVisualState(),
        zoomBand: ZoomBand.urban,
      );
      final payload = mapper.map(
        profile: profile,
        zoomProfile: ZoomStyleProfile.forBand(ZoomBand.urban),
        priority: priority,
        userTrafficEnabled: true,
      );

      expect(payload.usesNativeDefault, isTrue);
      expect(payload.styleJson, isNull);
      expect(payload.ruleCount, 0);
    });

    test('preview e mapa real compartilham a mesma paleta de cores', () {
      for (final MapSkin skin in BuiltinMapSkins.all) {
        final dayPalette = skin.appearance.day;
        final profile = SkinProfile.fromMapSkin(skin, brightness: Brightness.light);
        expect(profile.palette, dayPalette);
        expect(profile.ruleFor(MapFeatureCategory.water)?.fillColor, dayPalette.water);
        expect(profile.ruleFor(MapFeatureCategory.parkVegetation)?.fillColor, dayPalette.park);
        expect(profile.ruleFor(MapFeatureCategory.arterialAvenue)?.fillColor, dayPalette.primaryAvenue);
      }
    });
  });

  group('SkinContrastValidator', () {
    test('aprova todas as 12 skins nos modos diurno e noturno (24 paletas)', () {
      const validator = SkinContrastValidator();
      for (final MapSkin skin in BuiltinMapSkins.all) {
        for (final Brightness brightness in Brightness.values) {
          final profile = SkinProfile.fromMapSkin(skin, brightness: brightness);
          final report = validator.validate(profile);
          expect(
            report.isValid,
            isTrue,
            reason: '${skin.id}.${brightness.name} falhou: ${report.issues.join("; ")}',
          );
        }
      }
    });

    test('reprova paleta com contraste insuficiente e reporta motivos', () {
      const badSkin = MapSkin(
        id: 'bad_contrast',
        name: 'Bad Contrast',
        description: 'Skin de teste intencionalmente ilegível',
        category: MapSkinCategory.conventional,
        appearance: SkinAppearanceSpec(
          day: SkinPaletteSpec(
            background: Color(0xFF777777),
            cityBlock: Color(0xFF7A7A7A),
            park: Color(0xFF787878),
            water: Color(0xFF797979),
            secondaryStreet: Color(0xFF777777),
            primaryAvenue: Color(0xFF787878),
            avenueCasing: Color(0xFF777777),
            routeStroke: Color(0xFF797979),
            routeCasing: Color(0xFF777777),
            locationMarkerFill: Color(0xFFCCCCCC),
            locationMarkerHalo: Color(0xFFDDDDDD),
            gridAccent: Color(0xFF777777),
            cardSurface: Color(0xFF777777),
            cardBorder: Color(0xFF777777),
            textPrimary: Color(0xFF888888),
            textSecondary: Color(0xFF797979),
            accent: Color(0xFF777777),
          ),
          night: SkinPaletteSpec(
            background: Color(0xFF777777),
            cityBlock: Color(0xFF7A7A7A),
            park: Color(0xFF787878),
            water: Color(0xFF797979),
            secondaryStreet: Color(0xFF777777),
            primaryAvenue: Color(0xFF787878),
            avenueCasing: Color(0xFF777777),
            routeStroke: Color(0xFF797979),
            routeCasing: Color(0xFF777777),
            locationMarkerFill: Color(0xFFCCCCCC),
            locationMarkerHalo: Color(0xFFDDDDDD),
            gridAccent: Color(0xFF777777),
            cardSurface: Color(0xFF777777),
            cardBorder: Color(0xFF777777),
            textPrimary: Color(0xFF888888),
            textSecondary: Color(0xFF797979),
            accent: Color(0xFF777777),
          ),
        ),
      );
      const validator = SkinContrastValidator();
      final report = validator.validate(
        SkinProfile.fromMapSkin(badSkin, brightness: Brightness.light),
      );
      expect(report.isValid, isFalse);
      expect(report.issues, isNotEmpty);
    });
  });

  group('ZoomStyleController', () {
    test('respeita histerese evitando trocas bruscas e atualiza ao cruzar faixa', () {
      final controller = ZoomStyleController(
        hysteresisMargin: 0.35,
        initialBand: ZoomBand.urban,
      );

      // Dentro da margem de histerese inferior (13.5 - 0.35 = 13.15)
      final jitter = controller.resolve(13.25);
      expect(jitter.band, ZoomBand.urban);
      expect(jitter.changed, isFalse);

      // Cruzou para regional
      final toRegional = controller.resolve(12.5);
      expect(toRegional.band, ZoomBand.regional);
      expect(toRegional.changed, isTrue);

      // Cruzou para visão geral
      final toOverview = controller.resolve(9.0);
      expect(toOverview.band, ZoomBand.overview);
      expect(toOverview.changed, isTrue);
      expect(toOverview.profile.localRoadVisibility, MapElementVisibility.off);

      // Cruzou para nível de rua
      final toStreet = controller.resolve(17.2);
      expect(toStreet.band, ZoomBand.street);
      expect(toStreet.changed, isTrue);
      expect(toStreet.profile.localRoadLabels, MapElementVisibility.on);
    });
  });

  group('NavigationPriorityController', () {
    test('impõe ordem estrita de prioridade 1..6 e proíbe alterações perigosas', () {
      const controller = NavigationPriorityController();
      final decision = controller.evaluate(
        navigationState: const NavigationVisualState(
          isNavigating: true,
          trafficEnabled: true,
          safetyAlertsEnabled: true,
          maneuverBannerVisible: true,
        ),
        zoomBand: ZoomBand.street,
      );

      expect(
        decision.orderedPriorities,
        <NavigationLayerPriority>[
          NavigationLayerPriority.activeRoute,
          NavigationLayerPriority.vehiclePosition,
          NavigationLayerPriority.nextManeuver,
          NavigationLayerPriority.safetyAlerts,
          NavigationLayerPriority.traffic,
          NavigationLayerPriority.skinDecoration,
        ],
      );
      expect(decision.allowParallelRoutePolylines, isFalse);
      expect(decision.allowNativeMarkerReplacement, isFalse);
      expect(decision.allowDisablingNavigationUI, isFalse);
      expect(decision.preserveTrafficLayer, isTrue);
      expect(decision.preserveSafetyAlerts, isTrue);
      expect(decision.forceAllDrivableRoadsVisible, isTrue);
      expect(decision.suppressDecorativeBuildings, isTrue);
      expect(decision.preferAutoNightMode, isTrue);
    });
  });

  group('SkinRendererAdapter', () {
    test('evita recálculos/aplicações redundantes quando nada muda e reage a troca de skin/modo/zoom', () async {
      final target = _FakeMapStyleTarget();
      final adapter = SkinRendererAdapter()..attachTarget(target);

      final first = await adapter.render(
        skin: BuiltinMapSkins.obsidianGrid,
        brightness: Brightness.dark,
        zoom: 14.5,
      );
      expect(first.status, SkinRenderStatus.applied);
      expect(adapter.applyCount, 1);

      // Mesma skin, modo e faixa de zoom (pequena variação dentro de urban)
      final unchanged = await adapter.render(
        skin: BuiltinMapSkins.obsidianGrid,
        brightness: Brightness.dark,
        zoom: 14.8,
      );
      expect(unchanged.status, SkinRenderStatus.skippedUnchanged);
      expect(adapter.applyCount, 1);

      // Mudança para outra skin
      final switched = await adapter.render(
        skin: BuiltinMapSkins.azureKeys,
        brightness: Brightness.light,
        zoom: 14.8,
      );
      expect(switched.status, SkinRenderStatus.applied);
      expect(adapter.applyCount, 2);

      // Mudança para modo noturno
      final night = await adapter.render(
        skin: BuiltinMapSkins.azureKeys,
        brightness: Brightness.dark,
        zoom: 14.8,
      );
      expect(night.status, SkinRenderStatus.applied);
      expect(adapter.applyCount, 3);

      // Mudança real de faixa de zoom
      final zoomedOut = await adapter.render(
        skin: BuiltinMapSkins.azureKeys,
        brightness: Brightness.dark,
        zoom: 9.0,
      );
      expect(zoomedOut.status, SkinRenderStatus.applied);
      expect(zoomedOut.zoomBand, ZoomBand.overview);
      expect(adapter.applyCount, 4);
    });

    test('preserva UI nativa e trânsito durante navegação ativa quando SDK não suporta estilo customizado em rota', () async {
      final target = _FakeMapStyleTarget();
      final adapter = SkinRendererAdapter()..attachTarget(target);

      final result = await adapter.render(
        skin: BuiltinMapSkins.slateHarbor,
        brightness: Brightness.dark,
        zoom: 16.5,
        navigationState: const NavigationVisualState(
          isNavigating: true,
          trafficEnabled: true,
          maneuverBannerVisible: true,
        ),
      );

      expect(result.status, SkinRenderStatus.keptNativeDuringNavigation);
      expect(target.appliedStyles, isEmpty);
      expect(target.trafficHistory.last, isTrue);
      expect(target.buildingsHistory.last, isFalse);
      expect(target.appliedNightModes.last, isNull); // NavigationForceNightMode.auto
    });

    test('faz fallback automático para Standard quando o SDK lança erro ao aplicar JSON', () async {
      final target = _FakeMapStyleTarget(throwOnApply: true);
      final adapter = SkinRendererAdapter()..attachTarget(target);

      final result = await adapter.render(
        skin: BuiltinMapSkins.sunsetCauseway,
        brightness: Brightness.light,
        zoom: 14.0,
      );

      expect(result.status, SkinRenderStatus.fallbackToStandard);
      expect(result.effectiveSkinId, BuiltinMapSkins.standardId);
      expect(target.appliedStyles.last, isNull);
    });

    test('aplica fallback seguro quando o SDK não suporta setMapStyle JSON', () async {
      final target = _FakeMapStyleTarget(
        capabilities: const SdkStyleCapabilities(
          supportsJsonMapStyle: false,
          supportsColorScheme: true,
          supportsTrafficToggle: true,
        ),
      );
      final adapter = SkinRendererAdapter()..attachTarget(target);

      final result = await adapter.render(
        skin: BuiltinMapSkins.retroSynthwave,
        brightness: Brightness.dark,
        zoom: 14.0,
      );

      expect(result.status, SkinRenderStatus.unsupportedBySdk);
      expect(target.appliedStyles, isEmpty);
      expect(target.appliedColorSchemes.last, Brightness.dark);
    });
  });
}
