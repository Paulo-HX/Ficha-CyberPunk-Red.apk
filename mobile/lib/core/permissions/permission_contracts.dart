import 'package:equatable/equatable.dart';

enum AppPermissionType {
  locationWhenInUse,
  locationAlways,
  notifications,
}

enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  notRequested,
}

class PermissionSnapshot extends Equatable {
  const PermissionSnapshot({
    required this.whenInUseLocation,
    required this.alwaysLocation,
    required this.notifications,
  });

  const PermissionSnapshot.initial()
      : whenInUseLocation = AppPermissionStatus.notRequested,
        alwaysLocation = AppPermissionStatus.notRequested,
        notifications = AppPermissionStatus.notRequested;

  final AppPermissionStatus whenInUseLocation;
  final AppPermissionStatus alwaysLocation;
  final AppPermissionStatus notifications;

  bool get hasForegroundLocation =>
      whenInUseLocation == AppPermissionStatus.granted;

  bool get hasBackgroundLocation =>
      alwaysLocation == AppPermissionStatus.granted;

  @override
  List<Object?> get props => [whenInUseLocation, alwaysLocation, notifications];
}

abstract interface class PermissionCoordinator {
  Future<PermissionSnapshot> currentStatus();
  Future<AppPermissionStatus> requestForegroundLocation();
  Future<AppPermissionStatus> requestBackgroundLocation();
  Future<AppPermissionStatus> requestNotifications();
  Future<bool> openAppSettings();
}
