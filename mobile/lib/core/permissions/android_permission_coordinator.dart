import 'package:permission_handler/permission_handler.dart';

import 'permission_contracts.dart';

/// Implementação Android/iOS de permissões utilizando permission_handler,
/// solicitando apenas localização em primeiro plano e notificações na fase atual.
class AndroidPermissionCoordinator implements PermissionCoordinator {
  const AndroidPermissionCoordinator();

  @override
  Future<PermissionSnapshot> currentStatus() async {
    final location = await Permission.locationWhenInUse.status;
    final notifications = await Permission.notification.status;

    return PermissionSnapshot(
      whenInUseLocation: _mapStatus(location),
      alwaysLocation: AppPermissionStatus.notRequested,
      notifications: _mapStatus(notifications),
    );
  }

  @override
  Future<AppPermissionStatus> requestForegroundLocation() async {
    final result = await Permission.locationWhenInUse.request();
    return _mapStatus(result);
  }

  @override
  Future<AppPermissionStatus> requestBackgroundLocation() async {
    // Diretriz de privacidade: não solicitar localização contínua em segundo plano
    // enquanto o Foreground Service atender a navegação ativa.
    return AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> requestNotifications() async {
    final result = await Permission.notification.request();
    return _mapStatus(result);
  }

  @override
  Future<bool> openAppSettings() => openAppSettings();

  AppPermissionStatus _mapStatus(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted ||
      PermissionStatus.provisional =>
        AppPermissionStatus.granted,
      PermissionStatus.permanentlyDenied => AppPermissionStatus.permanentlyDenied,
      PermissionStatus.restricted => AppPermissionStatus.restricted,
      PermissionStatus.denied ||
      PermissionStatus.limited =>
        AppPermissionStatus.denied,
    };
  }
}
