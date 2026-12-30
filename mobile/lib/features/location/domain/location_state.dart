import 'package:equatable/equatable.dart';

import '../../../core/permissions/permission_contracts.dart';
import '../../../shared/models/geo_models.dart';

class LocationState extends Equatable {
  const LocationState({
    required this.permissions,
    required this.isTrackingActive,
    this.latestFix,
    this.errorMessage,
  });

  const LocationState.initial()
      : permissions = const PermissionSnapshot.initial(),
        isTrackingActive = false,
        latestFix = null,
        errorMessage = null;

  final PermissionSnapshot permissions;
  final bool isTrackingActive;
  final DriverLocationFix? latestFix;
  final String? errorMessage;

  @override
  List<Object?> get props => [permissions, isTrackingActive, latestFix, errorMessage];
}
