import 'dart:async';

import 'package:ctrlgo/features/navigation/data/google_roads_speed_limits.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/places/data/google_nearby_parking.dart';
import 'package:ctrlgo/features/places/domain/parking.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_markers.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'fixtures.dart';

/// Answers with the recorded car or walk fixture. Set [hold] to keep the
/// next answers pending (RoutesLoading), [failWith] to fail (NoRoute), or
/// [empty] for no route at all.
class FixtureRoutesRepository implements RoutesRepository {
  final List<RouteQueryCall> calls = [];
  Completer<void>? hold;
  Exception? failWith;
  bool empty = false;

  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
  }) async {
    calls.add((from: from, to: to, mode: mode));
    if (hold case final h?) await h.future;
    if (failWith case final e?) throw e;
    if (empty) return const [];
    return parseRoutes(
      fixtureJson(
        mode == TravelMode.car
            ? 'routes/car_bangsar_south_klcc.json'
            : 'routes/walk_bangsar_south_klcc.json',
      ),
    );
  }
}

typedef RouteQueryCall = ({Waypoint from, Waypoint to, TravelMode mode});

/// Plain markers: painting real bubbles needs real async.
class FakeRouteMarkerPainter extends RouteMarkerPainter {
  const new();

  @override
  Future<BitmapDescriptor> etaBubble(
    String text, {
    required bool selected,
    required Brightness brightness,
  }) async => BitmapDescriptor.defaultMarker;

  @override
  Future<BitmapDescriptor> pin({required Brightness brightness}) async =>
      BitmapDescriptor.defaultMarker;
}

/// Limits from the recorded Roads fixture, sampled the way the real
/// repository samples.
class FixtureSpeedLimits implements SpeedLimitRepository {
  @override
  Future<SpeedLimitProfile> limitsAlong(RouteOption route) async =>
      parseSpeedLimits(
        fixtureJson('roads/speed_limits_bangsar_south_klcc.json'),
        sampleAlong(route, spacingM: 150),
      );
}

/// The recorded car park near Suria KLCC, wherever you ask.
class FixtureParking implements NearbyParkingRepository {
  int asks = 0;

  @override
  Future<ParkingSpot?> nearest(
    double lat,
    double lng, {
    double radiusM = 500,
  }) async {
    asks++;
    return parseNearestParking(
      fixtureJson('places/nearby_parking_klcc.json'),
      lat,
      lng,
    );
  }
}
