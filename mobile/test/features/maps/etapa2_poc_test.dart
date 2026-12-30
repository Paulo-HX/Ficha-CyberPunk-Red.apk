import 'package:atlas_navigation/core/config/app_providers.dart';
import 'package:atlas_navigation/core/constants/app_constants.dart';
import 'package:atlas_navigation/core/errors/app_failure.dart';
import 'package:atlas_navigation/core/permissions/permission_contracts.dart';
import 'package:atlas_navigation/features/maps/domain/navigation_poc_controller.dart';
import 'package:atlas_navigation/features/navigation/data/native_kotlin_nav_adapter.dart';
import 'package:atlas_navigation/shared/models/geo_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePermissionCoordinator implements PermissionCoordinator {
  _FakePermissionCoordinator({
    required this.locationStatus,
    this.notificationStatus = AppPermissionStatus.denied,
  });

  AppPermissionStatus locationStatus;
  AppPermissionStatus notificationStatus;

  @override
  Future<PermissionSnapshot> currentStatus() async {
    return PermissionSnapshot(
      whenInUseLocation: locationStatus,
      alwaysLocation: AppPermissionStatus.notRequested,
      notifications: notificationStatus,
    );
  }

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<AppPermissionStatus> requestBackgroundLocation() async =>
      AppPermissionStatus.denied;

  @override
  Future<AppPermissionStatus> requestForegroundLocation() async => locationStatus;

  @override
  Future<AppPermissionStatus> requestNotifications() async => notificationStatus;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AppConstants.nativeNavigationChannel);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('Etapa 2 — Prova Técnica & Guardrails de Chave/Cota', () {
    test('NativeKotlinNavAdapter reads Android capabilities without exposing key', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        if (call.method == 'getPlatformCapabilities') {
          return <String, Object?>{
            'platform': 'android',
            'sdkInt': 34,
            'meetsMinSdk24': true,
            'hasMapsApiKey': false,
            'nativeBridgeReady': true,
          };
        }
        return null;
      });

      final adapter = NativeKotlinNavAdapter();
      final report = await adapter.getPlatformCapabilities();

      expect(report.platform, 'android');
      expect(report.sdkInt, 34);
      expect(report.meetsMinSdk24, isTrue);
      expect(report.hasMapsApiKey, isFalse);
      expect(report.nativeBridgeReady, isTrue);
      await adapter.dispose();
    });

    test('NativeKotlinNavAdapter throws explicit error when fallback is not approved', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        throw PlatformException(
          code: 'FALLBACK_NOT_ACTIVATED',
          message: 'Fallback Kotlin aguarda aprovação.',
        );
      });

      final adapter = NativeKotlinNavAdapter();
      await expectLater(
        () => adapter.startGuidance(
          destination: const GeoPoint(latitude: -23.55, longitude: -46.63),
        ),
        throwsA(isA<MapProviderFailure>()),
      );
      await adapter.dispose();
    });

    test('NavigationPocController blocks SDK init when MAPS_API_KEY is absent', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        return <String, Object?>{
          'platform': 'android',
          'sdkInt': 34,
          'meetsMinSdk24': true,
          'hasMapsApiKey': false,
          'nativeBridgeReady': true,
        };
      });

      final container = ProviderContainer(
        overrides: [
          permissionCoordinatorProvider.overrideWithValue(
            _FakePermissionCoordinator(locationStatus: AppPermissionStatus.granted),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(navigationPocControllerProvider.notifier);
      await notifier.inspectPrerequisites();
      await notifier.startSdkSession();

      final state = container.read(navigationPocControllerProvider);
      expect(state.isSessionActive, isFalse);
      expect(state.errorMessage, contains('MAPS_API_KEY ausente'));
      expect(
        state.checks.firstWhere((c) => c.id == 'map').status,
        PocCheckStatus.blockedMissingConfig,
      );
      expect(state.checks.length, 10);
    });

    test('NavigationPocController blocks SDK init when GPS permission is denied', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        return <String, Object?>{
          'platform': 'android',
          'sdkInt': 34,
          'meetsMinSdk24': true,
          'hasMapsApiKey': true,
          'nativeBridgeReady': true,
        };
      });

      final container = ProviderContainer(
        overrides: [
          permissionCoordinatorProvider.overrideWithValue(
            _FakePermissionCoordinator(locationStatus: AppPermissionStatus.denied),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(navigationPocControllerProvider.notifier);
      await notifier.inspectPrerequisites();
      await notifier.startSdkSession();

      final state = container.read(navigationPocControllerProvider);
      expect(state.isSessionActive, isFalse);
      expect(state.errorMessage, contains('permissão de localização'));
    });

    test('NavigationPocController enforces 50 req/day local cap & rejects fake GPS route', () async {
      final container = ProviderContainer(
        overrides: [
          permissionCoordinatorProvider.overrideWithValue(
            _FakePermissionCoordinator(
              locationStatus: AppPermissionStatus.granted,
              notificationStatus: AppPermissionStatus.granted,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(navigationPocControllerProvider.notifier);
      await notifier.requestNotificationPermission();
      await notifier.startNearbyGuidanceFromCurrentFix();

      final state = container.read(navigationPocControllerProvider);
      expect(state.maxPocRouteRequests, 50);
      expect(state.hasQuotaRemaining, isTrue);
      expect(state.permissions.notifications, AppPermissionStatus.granted);
      expect(state.errorMessage, contains('Nenhuma coordenada simulada'));

      const exhausted = NavigationPocState(
        isCheckingEnvironment: false,
        isSessionActive: true,
        isGuidanceActive: false,
        voiceEnabled: true,
        routeRequestsUsed: 50,
        maxPocRouteRequests: 50,
        capabilities: PlatformCapabilityReport.unknown(),
        permissions: PermissionSnapshot.initial(),
        checks: <PocCheckItem>[],
        logs: <String>[],
      );
      expect(exhausted.hasQuotaRemaining, isFalse);
    });
  });
}
