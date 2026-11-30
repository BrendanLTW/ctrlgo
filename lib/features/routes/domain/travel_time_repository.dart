import 'package:ctrlgo/core/location/geo_position.dart';

/// How long the drive takes now, with traffic (Home and Work cards, US-15).
abstract interface class TravelTimeRepository {
  /// Null when it can't be worked out (offline, no route).
  Future<Duration?> drivingTime({
    required GeoPosition from,
    required ({double lat, double lng}) to,
  });
}

// shortcut: no travel times until the Routes repository (1.6) implements
// this; Home and Work cards show none meanwhile.
class NoTravelTimes implements TravelTimeRepository {
  const new();

  @override
  Future<Duration?> drivingTime({
    required GeoPosition from,
    required ({double lat, double lng}) to,
  }) async => null;
}
