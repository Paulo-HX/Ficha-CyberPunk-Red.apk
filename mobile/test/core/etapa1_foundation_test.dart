import 'package:atlas_navigation/core/config/app_environment.dart';
import 'package:atlas_navigation/core/config/feature_flags.dart';
import 'package:atlas_navigation/core/errors/app_failure.dart';
import 'package:atlas_navigation/core/network/api_endpoints.dart';
import 'package:atlas_navigation/core/permissions/permission_contracts.dart';
import 'package:atlas_navigation/core/utils/geo_math.dart';
import 'package:atlas_navigation/features/location/domain/location_state.dart';
import 'package:atlas_navigation/features/navigation/domain/navigation_state.dart';
import 'package:atlas_navigation/main.dart';
import 'package:atlas_navigation/shared/models/geo_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Etapa 1 — Core & Domain Foundation', () {
    test('AppEnvironment defaults safely to development', () {
      final env = AppEnvironment.fromDartDefines();
      expect(env.env, AppEnv.development);
      expect(env.enableDebugLogs, isTrue);
    });

    test('FeatureFlags keep paid SDKs and background features gated off', () {
      const flags = FeatureFlags();
      expect(flags.enableGoogleNavigationPlugin, isFalse);
      expect(flags.enableNativeKotlinFallback, isTrue);
      expect(flags.enableLocationTracking, isFalse);
      expect(flags.enableForegroundNavigationService, isFalse);
      expect(flags.enableSessionRecovery, isFalse);
    });

    test('ApiEndpoints builds lean REST URLs', () {
      const endpoints = ApiEndpoints(apiBaseUrl: 'https://example.invalid/api/v1');
      expect(endpoints.health, 'https://example.invalid/api/v1/health');
      expect(endpoints.placesSearch, 'https://example.invalid/api/v1/places/search');
      expect(endpoints.computeRoutes, 'https://example.invalid/api/v1/routes/compute');
    });

    test('GeoMath classifies GPS signal quality explicitly', () {
      expect(GeoMath.classifyAccuracy(null), LocationFixQuality.noSignal);
      expect(GeoMath.classifyAccuracy(-1), LocationFixQuality.noSignal);
      expect(GeoMath.classifyAccuracy(10), LocationFixQuality.currentExact);
      expect(GeoMath.classifyAccuracy(45), LocationFixQuality.estimated);
      expect(GeoMath.classifyAccuracy(150), LocationFixQuality.lowPrecision);
    });

    test('GeoMath computes distance and bearing deterministically', () {
      const marcoZero = GeoPoint(latitude: -23.55052, longitude: -46.633308);
      const paulista = GeoPoint(latitude: -23.561414, longitude: -46.655882);

      final meters = GeoMath.distanceMeters(marcoZero, paulista);
      final bearing = GeoMath.bearingDegrees(marcoZero, paulista);

      expect(meters, greaterThan(2300));
      expect(meters, lessThan(2900));
      expect(bearing, greaterThan(220));
      expect(bearing, lessThan(260));
    });

    test('LocationState and NavigationState start safely with no fake data', () {
      const locationState = LocationState.initial();
      const navigationState = NavigationState.initial();

      expect(locationState.isTrackingActive, isFalse);
      expect(locationState.latestFix, isNull);
      expect(locationState.permissions.hasForegroundLocation, isFalse);
      expect(navigationState.phase, NavigationPhase.idle);
      expect(navigationState.destination, isNull);
      expect(navigationState.selectedRoute, isNull);
    });

    test('PermissionSnapshot reports initial unrequested permissions', () {
      const perms = PermissionSnapshot.initial();
      expect(perms.hasForegroundLocation, isFalse);
      expect(perms.hasBackgroundLocation, isFalse);
    });

    test('AppFailure sealed subtypes preserve code and message', () {
      const failure = LocationFailure('Sinal indisponível', code: 'NO_FIX');
      expect(failure.message, 'Sinal indisponível');
      expect(failure.code, 'NO_FIX');
    });
  });

  group('Etapa 1 — Core Navigation Shell UI', () {
    testWidgets('HomeShellPage navigates across all 5 core tabs and switches theme', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: AtlasNavApp()));

      expect(find.text('Prova Técnica — Google Navigation'), findsOneWidget);

      await tester.tap(find.text('GPS'));
      await tester.pumpAndSettle();
      expect(find.text('Localização & Permissões GPS'), findsOneWidget);

      await tester.tap(find.text('Destinos'));
      await tester.pumpAndSettle();
      expect(find.text('Destinos & Rotas'), findsOneWidget);

      await tester.tap(find.text('Navegar'));
      await tester.pumpAndSettle();
      expect(find.text('Navegação Curva a Curva'), findsOneWidget);

      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Aparência de Condução'), findsOneWidget);
      expect(find.byType(SegmentedButton<ThemeMode>), findsOneWidget);

      await tester.tap(find.text('Noite'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });
  });
}
