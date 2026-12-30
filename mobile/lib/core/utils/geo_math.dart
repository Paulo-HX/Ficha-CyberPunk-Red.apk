import 'dart:math' as math;

import '../constants/app_constants.dart';
import '../../shared/models/geo_models.dart';

class GeoMath {
  const GeoMath._();

  static const double _earthRadiusMeters = 6371000.0;

  static double distanceMeters(GeoPoint a, GeoPoint b) {
    final dLat = _toRadians(b.latitude - a.latitude);
    final dLon = _toRadians(b.longitude - a.longitude);
    final lat1 = _toRadians(a.latitude);
    final lat2 = _toRadians(b.latitude);

    final sinHalfLat = math.sin(dLat / 2.0);
    final sinHalfLon = math.sin(dLon / 2.0);

    final h = sinHalfLat * sinHalfLat +
        math.cos(lat1) * math.cos(lat2) * sinHalfLon * sinHalfLon;
    final c = 2.0 * math.atan2(math.sqrt(h), math.sqrt(math.max(0.0, 1.0 - h)));
    return _earthRadiusMeters * c;
  }

  static double bearingDegrees(GeoPoint from, GeoPoint to) {
    final lat1 = _toRadians(from.latitude);
    final lat2 = _toRadians(to.latitude);
    final dLon = _toRadians(to.longitude - from.longitude);

    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final degrees = _toDegrees(math.atan2(y, x));
    return (degrees + 360.0) % 360.0;
  }

  /// Classifica a precisão do sinal GPS de acordo com os estados explícitos da seção 8.
  static LocationFixQuality classifyAccuracy(double? accuracyMeters) {
    if (accuracyMeters == null || accuracyMeters.isNaN || accuracyMeters <= 0) {
      return LocationFixQuality.noSignal;
    }
    if (accuracyMeters <= AppConstants.highAccuracyThresholdMeters) {
      return LocationFixQuality.currentExact;
    }
    if (accuracyMeters <= AppConstants.lowAccuracyThresholdMeters) {
      return LocationFixQuality.estimated;
    }
    return LocationFixQuality.lowPrecision;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
  static double _toDegrees(double radians) => radians * 180.0 / math.pi;
}
