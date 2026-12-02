import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';

/// Reuses an answer for the same trip within [ttl] (PRD §9 cost control):
/// switching modes back and forth, or reopening the same destination, costs
/// one request. A start within [nearM] of a cached one counts as the same,
/// so GPS drift still hits the cache.
class CachedRoutesRepository implements RoutesRepository {
  new(
    this._inner,
    this._clock, {
    this.ttl = const Duration(seconds: 60),
    this.nearM = 100,
  });

  final RoutesRepository _inner;
  final Clock _clock;
  final Duration ttl;
  final double nearM;
  final _entries =
      <
        ({
          Waypoint from,
          Waypoint to,
          TravelMode mode,
          RoutePrefs prefs,
          DateTime at,
          List<RouteOption> routes,
        })
      >[];

  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
    RoutePrefs prefs = const RoutePrefs(),
  }) async {
    final now = _clock.now();
    _entries.removeWhere((e) => now.difference(e.at) >= ttl);
    for (final e in _entries) {
      if (e.to == to &&
          e.mode == mode &&
          e.prefs == prefs &&
          _same(e.from, from)) {
        return e.routes;
      }
    }
    final routes = await _inner.routes(
      from: from,
      to: to,
      mode: mode,
      prefs: prefs,
    );
    _entries.add((
      from: from,
      to: to,
      mode: mode,
      prefs: prefs,
      at: now,
      routes: routes,
    ));
    return routes;
  }

  // Distance, not a rounded grid: two fixes a metre apart can sit on
  // either side of a grid line.
  bool _same(Waypoint a, Waypoint b) => switch ((a, b)) {
    (
      WaypointAt(lat: final la, lng: final na),
      WaypointAt(lat: final lb, lng: final nb),
    ) =>
      distanceMeters(la, na, lb, nb) <= nearM,
    _ => a == b,
  };
}
