import 'package:equatable/equatable.dart';

class GeoPoint extends Equatable {
  const GeoPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Estados explícitos de precisão exigidos pela seção 8:
/// nunca apresentar localização imprecisa como exata.
enum LocationFixQuality {
  currentExact,
  estimated,
  lowPrecision,
  noSignal,
}

class DriverLocationFix extends Equatable {
  const DriverLocationFix({
    required this.point,
    required this.accuracyMeters,
    required this.quality,
    required this.timestampUtc,
    this.headingDegrees,
    this.speedMetersPerSecond,
  });

  final GeoPoint? point;
  final double? accuracyMeters;
  final LocationFixQuality quality;
  final DateTime timestampUtc;
  final double? headingDegrees;
  final double? speedMetersPerSecond;

  @override
  List<Object?> get props => [
        point,
        accuracyMeters,
        quality,
        timestampUtc,
        headingDegrees,
        speedMetersPerSecond,
      ];
}

class PlaceSummary extends Equatable {
  const PlaceSummary({
    required this.id,
    required this.name,
    required this.location,
    this.formattedAddress,
  });

  final String id;
  final String name;
  final GeoPoint location;
  final String? formattedAddress;

  @override
  List<Object?> get props => [id, name, location, formattedAddress];
}

class RouteOptionSummary extends Equatable {
  const RouteOptionSummary({
    required this.id,
    required this.description,
    required this.distanceMeters,
    required this.durationSeconds,
    this.staticDurationSeconds,
    this.hasTolls = false,
  });

  final String id;
  final String description;
  final int distanceMeters;
  final int durationSeconds;
  final int? staticDurationSeconds;
  final bool hasTolls;

  @override
  List<Object?> get props => [
        id,
        description,
        distanceMeters,
        durationSeconds,
        staticDurationSeconds,
        hasTolls,
      ];
}
