import 'package:freezed_annotation/freezed_annotation.dart';

part 'route_option.freezed.dart';

typedef LatLngPoint = ({double lat, double lng});

/// Car and walk now (FR-03); motorcycle and transit arrive in Phase 4.
enum TravelMode {
  car,
  motorcycle,
  walk;

  /// On the road with traffic, tolls and highways (not walking).
  bool get drives => this != walk;
}

/// What to keep off a driving route (US-5), sent to the provider. Best
/// effort: in Malaysia Google can't always avoid tolls (checked
/// 2026-12-02), so the app never promises a toll-free route.
@freezed
abstract class RoutePrefs with _$RoutePrefs {
  const factory({
    @Default(false) bool avoidTolls,
    @Default(false) bool avoidHighways,
    @Default(false) bool avoidFerries,
  }) = _RoutePrefs;
}

/// Where a route starts or ends: a coordinate, or a place from search by
/// its provider id (no coordinates needed).
@freezed
sealed class Waypoint with _$Waypoint {
  const factory at(double lat, double lng) = WaypointAt;
  const factory place(String placeId) = WaypointPlace;
}

/// DESIGN §2.4 traffic meaning colours.
enum TrafficLevel { clear, moderate, heavy }

/// Traffic along points [start, end) of a route's polyline.
typedef TrafficSegment = ({int start, int end, TrafficLevel level});

/// What to do at a step (the Routes API's maneuvers, plus [arrive] for the
/// end of the route).
enum Maneuver {
  depart,
  straight,
  turnLeft,
  turnRight,
  slightLeft,
  slightRight,
  sharpLeft,
  sharpRight,
  uTurnLeft,
  uTurnRight,
  rampLeft,
  rampRight,
  forkLeft,
  forkRight,
  merge,
  roundaboutLeft,
  roundaboutRight,
  ferry,
  nameChange,
  arrive,
  unknown,
}

/// One turn-by-turn instruction. [startIndex] is the route polyline point
/// where it begins, so guidance can measure along the route to it.
@freezed
abstract class RouteStep with _$RouteStep {
  const factory({
    required Maneuver maneuver,
    required int startIndex,

    /// As the provider words it, e.g. "Turn right onto Jalan Bangsar".
    @Default('') String instruction,
    @Default(0) int distanceM,
  }) = _RouteStep;
}

/// One way to get there (US-2): what the route card and the map show.
@freezed
abstract class RouteOption with _$RouteOption {
  const factory({
    /// With traffic, as the provider expects it now.
    required Duration duration,

    /// The same route with no traffic.
    required Duration typicalDuration,
    required int distanceM,
    required List<LatLngPoint> points,

    /// Road names to tell routes apart, e.g. "Federal Hwy".
    @Default('') String via,
    @Default([]) List<TrafficSegment> traffic,

    /// The provider's recommended route.
    @Default(false) bool recommended,

    /// Turn by turn, in order; the first is the departure.
    @Default([]) List<RouteStep> steps,

    /// The provider says the route uses a toll road.
    @Default(false) bool hasTolls,
  }) = _RouteOption;
  const new _();

  /// Minutes lost to traffic; never negative.
  Duration get delay {
    final d = duration - typicalDuration;
    return d.isNegative ? Duration.zero : d;
  }

  /// The worst traffic anywhere on the route, for the card's dot.
  TrafficLevel get worstTraffic => traffic.fold(
    TrafficLevel.clear,
    (worst, s) => s.level.index > worst.index ? s.level : worst,
  );
}

abstract interface class RoutesRepository {
  /// Up to three options, recommended first. Empty when there's no route.
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
    RoutePrefs prefs = const RoutePrefs(),
  });
}
