import 'dart:math';

const _earthRadiusM = 6371000.0;

/// Great-circle distance in metres (haversine). Plenty accurate at city
/// scale; no ellipsoid needed.
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  double rad(double deg) => deg * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      pow(sin(dLat / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
  return 2 * _earthRadiusM * asin(sqrt(a));
}
