/// A car park near somewhere (Arrived's "Parking nearby").
typedef ParkingSpot = ({
  String placeId,
  String name,
  double lat,
  double lng,
  double distanceM,
});

abstract interface class NearbyParkingRepository {
  /// The closest car park within [radiusM] of (lat, lng), or null when
  /// there's none or it can't be had.
  Future<ParkingSpot?> nearest(double lat, double lng, {double radiusM = 500});
}

/// Walking minutes for [metres] at 4.8 km/h, rounded up: "2 min walk".
int walkMinutes(double metres) => (metres / 80).ceil().clamp(1, 999);
