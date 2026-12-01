import 'dart:math';

import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'guidance_engine.freezed.dart';

/// Everything the turn banner and nav panel show at one moment (FR-04).
@freezed
abstract class GuidanceState with _$GuidanceState {
  const factory({
    /// Where you are, moved onto the route line.
    required LatLngPoint snapped,

    /// How far along the route that is, in metres.
    required double alongM,

    /// The polyline segment you're on: points up to it are travelled.
    required int segment,

    /// How far your fix is from the route line (rerouting, 2.5).
    required double offRouteM,

    /// The next manoeuvre; [Maneuver.arrive] on the last stretch.
    required RouteStep next,
    required double toNextM,

    /// The one after it, for the "Then" strip; null when [next] is arrival.
    required RouteStep? then,

    /// The manoeuvre you last passed, and how far back it was: if you leave
    /// the route just after one, that's the turn you missed.
    required RouteStep? passed,
    required double passedM,
    required double remainingM,
    required Duration remaining,
    required DateTime eta,
    required bool arrived,
  }) = _GuidanceState;
}

/// Follows one drive along [route]. Pure Dart, fed fixes and the time, so
/// it's tested by replaying a recorded drive (no device, no GPS).
class GuidanceEngine {
  new(this.route, {this.arrivalRadiusM = 30})
    : assert(route.points.length >= 2, 'a route needs at least two points'),
      _steps = [...route.steps]..sort((a, b) => a.startIndex - b.startIndex) {
    _cum = [0];
    for (var i = 0; i + 1 < route.points.length; i++) {
      final (a, b) = (route.points[i], route.points[i + 1]);
      _cum.add(_cum.last + distanceMeters(a.lat, a.lng, b.lat, b.lng));
    }
  }

  final RouteOption route;

  /// Within this of the destination counts as there (PLAN 2.6).
  final double arrivalRadiusM;

  final List<RouteStep> _steps;

  /// Distance from the start to each polyline point.
  late final List<double> _cum;

  /// The segment of the last fix; the search for the next one starts here.
  int _segment = 0;

  /// Progress at the last fix; the snap resists going back past it.
  double _along = 0;
  bool _arrived = false;

  double get totalM => _cum.last;

  GuidanceState update(GeoPosition at, {required DateTime now}) {
    final hit = _snap(at.lat, at.lng);
    _segment = hit.segment;
    final along = _along = hit.along;
    final remainingM = max(0, totalM - along).toDouble();

    // A manoeuvre counts as passed once you're a metre beyond it.
    final ahead = _steps.where((s) => _cum[s.startIndex] > along + 1);
    final arrive = RouteStep(
      maneuver: Maneuver.arrive,
      startIndex: route.points.length - 1,
    );
    final next = ahead.firstOrNull ?? arrive;
    final then = next == arrive ? null : (ahead.skip(1).firstOrNull ?? arrive);
    final passed = _steps
        .where((s) => _cum[s.startIndex] <= along + 1)
        .lastOrNull;

    final end = route.points.last;
    _arrived =
        _arrived ||
        remainingM <= arrivalRadiusM ||
        distanceMeters(at.lat, at.lng, end.lat, end.lng) <= arrivalRadiusM;

    // The provider's time for the whole route, shared out by distance left.
    final remaining = totalM == 0
        ? Duration.zero
        : route.duration * (remainingM / totalM);
    return GuidanceState(
      snapped: hit.point,
      alongM: along,
      segment: hit.segment,
      offRouteM: hit.distance,
      next: next,
      toNextM: max(0, _cum[next.startIndex] - along).toDouble(),
      then: then,
      passed: passed,
      passedM: passed == null
          ? 0
          : max(0, along - _cum[passed.startIndex]).toDouble(),
      remainingM: remainingM,
      remaining: remaining,
      eta: now.add(remaining),
      arrived: _arrived,
    );
  }

  /// The closest point on the route to (lat, lng), looking a little behind
  /// the last fix (GPS jitter) and a fair way ahead, but not over the whole
  /// route: where a route passes the same street twice, that keeps you on
  /// the pass you're actually on.
  ({int segment, double along, LatLngPoint point, double distance}) _snap(
    double lat,
    double lng,
  ) {
    final last = route.points.length - 2;
    ({int segment, double along, LatLngPoint point, double distance})? best;
    double score(({double along, double distance}) h) =>
        // Going back more than GPS jitter (10 m) costs heavily, so at a
        // turnaround, where both passes are equally close, you stay on the
        // pass ahead. A real U-turn shows up as off-route instead.
        h.distance + (h.along < _along - 10 ? 1000 : 0);
    for (var i = max(0, _segment - 2); i <= min(last, _segment + 30); i++) {
      final hit = _project(i, lat, lng);
      if (best == null ||
          score((along: hit.along, distance: hit.distance)) <
              score((along: best.along, distance: best.distance))) {
        best = hit;
      }
    }
    return best!;
  }

  /// Projects onto segment [i] in a flat local frame around its start,
  /// which is accurate to well under a metre over a city block.
  ({int segment, double along, LatLngPoint point, double distance}) _project(
    int i,
    double lat,
    double lng,
  ) {
    final (a, b) = (route.points[i], route.points[i + 1]);
    final k = cos(a.lat * pi / 180);
    final (bx, by) = ((b.lng - a.lng) * k, b.lat - a.lat);
    final (px, py) = ((lng - a.lng) * k, lat - a.lat);
    final len2 = bx * bx + by * by;
    final t = len2 == 0 ? 0.0 : ((px * bx + py * by) / len2).clamp(0.0, 1.0);
    final point = (
      lat: a.lat + (b.lat - a.lat) * t,
      lng: a.lng + (b.lng - a.lng) * t,
    );
    return (
      segment: i,
      along: _cum[i] + t * (_cum[i + 1] - _cum[i]),
      point: point,
      distance: distanceMeters(lat, lng, point.lat, point.lng),
    );
  }
}
