import 'package:freezed_annotation/freezed_annotation.dart';

part 'route_option.freezed.dart';

typedef LatLngPoint = ({double lat, double lng});

/// Car and walk now (FR-03); motorcycle and transit arrive in Phase 4.
enum TravelMode { car, walk }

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
  });
}
