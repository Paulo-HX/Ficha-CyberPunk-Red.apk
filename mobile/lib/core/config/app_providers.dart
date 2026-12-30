import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/map_skins/data/local_map_skin_repository.dart';
import '../../features/map_skins/domain/map_skin_repository.dart';
import '../../features/map_skins/engine/skin_renderer_adapter.dart';
import '../../features/maps/data/google_nav_adapter.dart';
import '../../features/navigation/data/native_kotlin_nav_adapter.dart';
import '../permissions/android_permission_coordinator.dart';
import '../permissions/permission_contracts.dart';
import '../services/logger/app_logger.dart';
import 'app_environment.dart';
import 'feature_flags.dart';

final appEnvironmentProvider = Provider<AppEnvironment>((ref) {
  return AppEnvironment.fromDartDefines();
});

final featureFlagsProvider = Provider<FeatureFlags>((ref) {
  return const FeatureFlags();
});

final appLoggerProvider = Provider<AppLogger>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return AppLogger(enabled: env.enableDebugLogs);
});

final permissionCoordinatorProvider = Provider<PermissionCoordinator>((ref) {
  return const AndroidPermissionCoordinator();
});

final nativeKotlinNavProvider = Provider<NativeKotlinNavAdapter>((ref) {
  final adapter = NativeKotlinNavAdapter();
  ref.onDispose(adapter.dispose);
  return adapter;
});

final googleNavAdapterProvider = Provider<GoogleNavAdapter>((ref) {
  final adapter = GoogleNavAdapter();
  ref.onDispose(adapter.dispose);
  return adapter;
});

final skinPersistenceStoreProvider = Provider<SkinPersistenceStore>((ref) {
  return AndroidSkinPersistenceStore();
});

final mapSkinRepositoryProvider = Provider<MapSkinRepository>((ref) {
  return LocalMapSkinRepository(
    persistenceStore: ref.watch(skinPersistenceStoreProvider),
  );
});

final skinRendererAdapterProvider = Provider<SkinRendererAdapter>((ref) {
  return SkinRendererAdapter();
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
