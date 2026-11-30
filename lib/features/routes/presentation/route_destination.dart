import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:flutter/foundation.dart';

const routesPath = '/routes';

/// Where the Routes screen is heading, as it travels in the URL so a route
/// survives being rebuilt: a search result by place id, or a saved place by
/// coordinates.
@immutable
class RouteDestination {
  const new(this.name, this.waypoint);

  final String name;
  final Waypoint waypoint;

  /// `/routes?name=…&placeId=…` or `/routes?name=…&lat=…&lng=…`.
  String get location => Uri(
    path: routesPath,
    queryParameters: {
      'name': name,
      ...switch (waypoint) {
        WaypointPlace(:final placeId) => {'placeId': placeId},
        WaypointAt(:final lat, :final lng) => {'lat': '$lat', 'lng': '$lng'},
      },
    },
  ).toString();

  /// Null when the query doesn't describe a destination.
  static RouteDestination? fromQuery(Map<String, String> q) {
    final name = q['name'] ?? '';
    if (q['placeId'] case final id? when id.isNotEmpty) {
      return RouteDestination(name, Waypoint.place(id));
    }
    final lat = double.tryParse(q['lat'] ?? '');
    final lng = double.tryParse(q['lng'] ?? '');
    if (lat == null || lng == null) return null;
    return RouteDestination(name, Waypoint.at(lat, lng));
  }

  @override
  bool operator ==(Object other) =>
      other is RouteDestination &&
      other.name == name &&
      other.waypoint == waypoint;

  @override
  int get hashCode => Object.hash(name, waypoint);
}
