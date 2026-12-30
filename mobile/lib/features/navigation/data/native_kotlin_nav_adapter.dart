import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/services/contracts/maps_contracts.dart';
import '../../../shared/models/geo_models.dart';

class PlatformCapabilityReport extends Equatable {
  const PlatformCapabilityReport({
    required this.platform,
    required this.sdkInt,
    required this.meetsMinSdk24,
    required this.hasMapsApiKey,
    required this.nativeBridgeReady,
  });

  const PlatformCapabilityReport.unknown()
      : platform = 'unknown',
        sdkInt = 0,
        meetsMinSdk24 = false,
        hasMapsApiKey = false,
        nativeBridgeReady = false;

  final String platform;
  final int sdkInt;
  final bool meetsMinSdk24;
  final bool hasMapsApiKey;
  final bool nativeBridgeReady;

  @override
  List<Object?> get props => [
        platform,
        sdkInt,
        meetsMinSdk24,
        hasMapsApiKey,
        nativeBridgeReady,
      ];
}

/// Bridge nativa Kotlin via MethodChannel para diagnóstico do ambiente Android e
/// alternativa de fallback caso a prova técnica do google_navigation_flutter falhe.
class NativeKotlinNavAdapter implements NavigationProvider {
  NativeKotlinNavAdapter({
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(AppConstants.nativeNavigationChannel);

  final MethodChannel _channel;
  final StreamController<NavigationProgressSnapshot> _progressController =
      StreamController<NavigationProgressSnapshot>.broadcast();

  Future<PlatformCapabilityReport> getPlatformCapabilities() async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getPlatformCapabilities',
      );
      if (raw == null) {
        return const PlatformCapabilityReport.unknown();
      }
      return PlatformCapabilityReport(
        platform: (raw['platform'] as String?) ?? 'unknown',
        sdkInt: (raw['sdkInt'] as int?) ?? 0,
        meetsMinSdk24: (raw['meetsMinSdk24'] as bool?) ?? false,
        hasMapsApiKey: (raw['hasMapsApiKey'] as bool?) ?? false,
        nativeBridgeReady: (raw['nativeBridgeReady'] as bool?) ?? false,
      );
    } on MissingPluginException {
      return const PlatformCapabilityReport.unknown();
    } on PlatformException catch (error) {
      throw MapProviderFailure(
        error.message ?? 'Falha ao consultar capacidades nativas Android.',
        code: error.code,
      );
    }
  }

  @override
  Future<bool> initializeNavigationSession() async {
    try {
      final result = await _channel.invokeMethod<bool>('initializeNativeNavigation');
      return result ?? false;
    } on PlatformException catch (error) {
      throw MapProviderFailure(
        error.message ?? 'Fallback Kotlin não habilitado.',
        code: error.code,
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
    try {
      await _channel.invokeMethod<void>('startNativeGuidance', <String, Object?>{
        'latitude': destination.latitude,
        'longitude': destination.longitude,
        'label': destinationLabel,
        'avoidTolls': avoidTolls,
        'avoidHighways': avoidHighways,
      });
    } on PlatformException catch (error) {
      throw MapProviderFailure(
        error.message ?? 'Fallback Kotlin não habilitado.',
        code: error.code,
      );
    }
  }

  @override
  Future<void> stopGuidance() async {
    try {
      await _channel.invokeMethod<void>('stopNativeGuidance');
    } on PlatformException catch (error) {
      throw MapProviderFailure(
        error.message ?? 'Fallback Kotlin não habilitado.',
        code: error.code,
      );
    }
  }

  @override
  Future<void> setVoiceGuidanceEnabled(bool enabled) async {}

  @override
  Stream<NavigationProgressSnapshot> get progressStream => _progressController.stream;

  Future<void> dispose() async {
    await _progressController.close();
  }
}
