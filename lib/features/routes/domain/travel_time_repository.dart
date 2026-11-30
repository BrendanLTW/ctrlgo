import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';

/// How long the drive takes now, with traffic (Home and Work cards, US-15).
abstract interface class TravelTimeRepository {
  /// Null when it can't be worked out (offline, no route).
  Future<Duration?> drivingTime({
    required GeoPosition from,
    required LatLngPoint to,
  });
}

/// The recommended car route's time, from the routes repository (so its
/// 60 s cache covers repeated asks).
class RoutesTravelTime implements TravelTimeRepository {
  new(this._routes);

  final RoutesRepository _routes;

  @override
  Future<Duration?> drivingTime({
    required GeoPosition from,
    required LatLngPoint to,
  }) async {
    try {
      final routes = await _routes.routes(
        from: Waypoint.at(from.lat, from.lng),
        to: Waypoint.at(to.lat, to.lng),
        mode: TravelMode.car,
      );
      return routes.firstOrNull?.duration;
    } on Exception {
      // A card without a time beats an error on the Saved tab.
      return null;
    }
  }
}
