import 'dart:io';

import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/gpx.dart';
import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

final _now = DateTime.utc(2026, 11, 30, 9, 41);

GeoPosition _at(double lat, double lng) =>
    GeoPosition(lat: lat, lng: lng, timestamp: _now);

/// The banner at one moment: what's next, how far, what's left.
typedef _Banner = ({
  Maneuver next,
  String instruction,
  double toNextM,
  double remainingM,
  bool arrived,
});

_Banner _banner(GuidanceState s) => (
  next: s.next.maneuver,
  instruction: s.next.instruction,
  toNextM: s.toNextM,
  remainingM: s.remainingM,
  arrived: s.arrived,
);

void main() {
  // The recommended car route follows the recorded demo drive.
  final route = parseRoutes(fixtureJson('routes/car_bangsar_south_klcc.json'))
      .first;

  test('the route and the recorded drive are the same line', () {
    final drive = parseGpx(
      File('test_fixtures/bangsar_south_klcc.gpx').readAsStringSync(),
    );
    expect(route.points, hasLength(drive.length));
    for (final (i, p) in drive.indexed) {
      expect(route.points[i].lat, closeTo(p.lat, 1e-5));
      expect(route.points[i].lng, closeTo(p.lng, 1e-5));
    }
  });

  group('replaying the drive: the banner at 10 checkpoints', () {
    // Positions along the drive, 8 m to the side of the line like real GPS
    // (the first is exactly at the start). Expected values were worked out
    // separately with haversine distances along the GPX, not by this code.
    const checkpoints = [
      // (lat, lng) → next manoeuvre, its instruction, metres to it,
      // metres left, arrived.
      (
        3.1105000,
        101.6660000,
        Maneuver.turnRight,
        'Turn right onto Jalan Bangsar',
        786.0,
        7551.2,
        false,
      ),
      (
        3.1122398,
        101.6656787,
        Maneuver.turnRight,
        'Turn right onto Jalan Bangsar',
        589.4,
        7354.6,
        false,
      ),
      (
        3.1169105,
        101.6667847,
        Maneuver.turnRight,
        'Turn right onto Jalan Bangsar',
        39.3,
        6804.5,
        false,
      ),
      (
        3.1178228,
        101.6679648,
        Maneuver.slightLeft,
        'Keep left onto Jalan Travers',
        1777.7,
        6637.9,
        false,
      ),
      (
        3.1253041,
        101.6789525,
        Maneuver.slightLeft,
        'Keep left onto Jalan Travers',
        295.3,
        5155.4,
        false,
      ),
      (
        3.1320460,
        101.6856946,
        Maneuver.turnRight,
        'Turn right onto Jalan Tun Sambanthan',
        217.0,
        4093.2,
        false,
      ),
      (
        3.1420473,
        101.6946957,
        Maneuver.turnLeft,
        'Turn left onto Jalan Syed Putra',
        295.3,
        2589.7,
        false,
      ),
      (
        3.1518052,
        101.7034538,
        Maneuver.turnRight,
        'Turn right onto Jalan Sultan Ismail',
        216.9,
        1128.0,
        false,
      ),
      (
        3.1558075,
        101.7084567,
        Maneuver.turnLeft,
        'Turn left onto Jalan Ampang',
        138.9,
        416.6,
        false,
      ),
      (3.1579825, 101.7113567, Maneuver.arrive, '', 13.9, 13.9, true),
    ];

    test('every checkpoint, in order, on one engine', () {
      final engine = GuidanceEngine(route);
      for (final (i, (lat, lng, next, words, toNext, left, there))
          in checkpoints.indexed) {
        final b = _banner(engine.update(_at(lat, lng), now: _now));
        final why = 'checkpoint ${i + 1}';
        expect(b.next, next, reason: why);
        expect(b.instruction, words, reason: why);
        expect(b.toNextM, closeTo(toNext, 3), reason: why);
        expect(b.remainingM, closeTo(left, 3), reason: why);
        expect(b.arrived, there, reason: why);
      }
    });

    test('the GPS offset is measured, not hidden', () {
      final engine = GuidanceEngine(route);
      final (lat, lng, _, _, _, _, _) = checkpoints[1];
      expect(engine.update(_at(lat, lng), now: _now).offRouteM, closeTo(8, 1));
    });
  });

  test('"Then" is the manoeuvre after next, and arrival after the last', () {
    final engine = GuidanceEngine(route);
    var s = engine.update(_at(3.1105, 101.666), now: _now);
    expect(s.then?.maneuver, Maneuver.slightLeft);

    s = engine.update(_at(3.1558075, 101.7084567), now: _now);
    expect(s.next.maneuver, Maneuver.turnLeft);
    expect(s.then?.maneuver, Maneuver.arrive);

    s = engine.update(_at(3.1579825, 101.7113567), now: _now);
    expect(s.next.maneuver, Maneuver.arrive);
    expect(s.then, isNull);
  });

  test('ETA shares the route time out by distance left', () {
    final engine = GuidanceEngine(route);
    final start = engine.update(_at(3.1105, 101.666), now: _now);
    expect(start.remaining, route.duration);
    expect(start.eta, _now.add(route.duration));

    final half = engine.update(_at(3.1320460, 101.6856946), now: _now);
    final share = 4093.2 / engine.totalM;
    expect(
      half.remaining.inSeconds,
      closeTo(route.duration.inSeconds * share, 2),
    );
  });

  group('arrival', () {
    test('within 30 m of the destination counts', () {
      final engine = GuidanceEngine(route);
      // ~25 m short of the end, on the line.
      final s = engine.update(_at(3.15786, 101.71131), now: _now);
      expect(s.arrived, isTrue);
    });

    test('stays arrived if the next fix drifts back', () {
      final engine = GuidanceEngine(route)
        ..update(_at(3.1579825, 101.7113567), now: _now);
      final s = engine.update(_at(3.1574, 101.7106), now: _now);
      expect(s.arrived, isTrue);
    });

    test('not before', () {
      final s = GuidanceEngine(route)
          .update(_at(3.1558075, 101.7084567), now: _now);
      expect(s.arrived, isFalse);
    });
  });

  test('far from the line, it says how far (for rerouting)', () {
    final engine = GuidanceEngine(route);
    // ~150 m west of the start.
    final s = engine.update(_at(3.1105, 101.66465), now: _now);
    expect(s.offRouteM, closeTo(150, 10));
  });

  test('a route that doubles back keeps you on the pass you are on', () {
    // Out along a street and back on the same line.
    final there = [
      for (var i = 0; i <= 10; i++) (lat: 3.1 + i * 0.001, lng: 101.6),
    ];
    final loop = RouteOption(
      duration: const Duration(minutes: 10),
      typicalDuration: const Duration(minutes: 10),
      distanceM: 0,
      points: [...there, ...there.reversed.skip(1)],
    );
    final engine = GuidanceEngine(loop);
    // Drive out, step by step, then the first point on the way back.
    for (var i = 0; i <= 10; i++) {
      engine.update(_at(3.1 + i * 0.001, 101.6), now: _now);
    }
    final back = engine.update(_at(3.1095, 101.6), now: _now);
    // Halfway back down the last outbound block, not still on the way out.
    expect(back.alongM, greaterThan(engine.totalM / 2));
  });

  test('a route without steps still guides to arrival', () {
    final walk = parseRoutes(fixtureJson('routes/walk_bangsar_south_klcc.json'))
        .single;
    final s = GuidanceEngine(walk).update(_at(3.1105, 101.666), now: _now);
    expect(s.next.maneuver, Maneuver.arrive);
    expect(s.toNextM, closeTo(s.remainingM, 0.01));
  });
}
