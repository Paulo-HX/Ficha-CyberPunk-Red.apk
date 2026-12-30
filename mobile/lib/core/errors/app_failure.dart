import 'package:equatable/equatable.dart';

/// Falhas de domínio padronizadas para evitar vazamento de exceções técnicas na UI.
sealed class AppFailure extends Equatable {
  const AppFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class ConfigurationFailure extends AppFailure {
  const ConfigurationFailure(super.message, {super.code});
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure(super.message, {super.code});
}

final class LocationFailure extends AppFailure {
  const LocationFailure(super.message, {super.code});
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.code});
}

final class MapProviderFailure extends AppFailure {
  const MapProviderFailure(super.message, {super.code});
}
