import 'dart:async';
import 'dart:math';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/navigation/domain/rerouting.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/navigation/domain/voice_prompter.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/navigation/presentation/voice_guidance.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_location_permission_repository.dart';
import '../../helpers/fixtures.dart';

final RouteOption _route = parseRoutes(
  fixtureJson('routes/car_bangsar_south_klcc.json'),
).first;

/// Answers every reroute with a route from where you are back onto the
/// original at Jalan Travers (point 5), and counts the asks.
class _Reroutes implements RoutesRepository {
  final calls = <Waypoint>[];
  Exception? failWith;

  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
    RoutePrefs prefs = const RoutePrefs(),
  }) async {
    calls.add(from);
    if (failWith case final e?) throw e;
    final start = from as WaypointAt;
    return [
      RouteOption(
        duration: const Duration(minutes: 20),
        typicalDuration: const Duration(minutes: 16),
        distanceM: 7000,
        via: 'Jalan Travers',
        points: [(lat: start.lat, lng: start.lng), ..._route.points.skip(5)],
      ),
    ];
  }
}

class _Tts implements TextToSpeech {
  final said = <String>[];
  @override
  Future<void> speak(String text) async => said.add(text);
  @override
  Future<void> stop() async {}
}

class _Fixes implements PositionSource {
  final controller = StreamController<GeoPosition>.broadcast();
  @override
  Stream<GeoPosition> get positions => controller.stream;
}

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 1, 9, 41);
  @override
  DateTime now() => time;
}

class _NoLimits implements SpeedLimitRepository {
  @override
  Future<SpeedLimitProfile> limitsAlong(RouteOption route) async =>
      SpeedLimitProfile.empty;
}

/// Fixes every 10 m along [pts], from [from] metres in, for [metres].
List<LatLngPoint> _along(
  List<LatLngPoint> pts, {
  double from = 0,
  double metres = double.infinity,
}) {
  final out = <LatLngPoint>[];
  var walked = 0.0;
  for (var i = 0; i + 1 < pts.length; i++) {
    final (a, b) = (pts[i], pts[i + 1]);
    final len = distanceMeters(a.lat, a.lng, b.lat, b.lng);
    for (var d = 0.0; d < len; d += 10) {
      final at = walked + d;
      if (at >= from && at < from + metres) {
        final t = d / len;
        out.add((
          lat: a.lat + (b.lat - a.lat) * t,
          lng: a.lng + (b.lng - a.lng) * t,
        ));
      }
    }
    walked += len;
  }
  return out;
}

/// Straight on past [p] in the direction [from]→[p], every 10 m.
List<LatLngPoint> _straightOn(LatLngPoint from, LatLngPoint p, double metres) {
  final k = cos(p.lat * pi / 180);
  final (dx, dy) = ((p.lng - from.lng) * k, p.lat - from.lat);
  final n = sqrt(dx * dx + dy * dy);
  const degPerM = 1 / 111195.0;
  return [
    for (var d = 10.0; d <= metres; d += 10)
      (
        lat: p.lat + dy / n * d * degPerM,
        lng: p.lng + dx / n * d * degPerM / k,
      ),
  ];
}

void main() {
  late ProviderContainer container;
  late _Reroutes routes;
  late _Tts tts;
  late _Fixes fixes;
  late _Clock clock;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    routes = _Reroutes();
    tts = _Tts();
    fixes = _Fixes();
    clock = _Clock();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        locationPermissionRepositoryProvider.overrideWithValue(
          FakeLocationPermissionRepository(LocationAccess.whileUsing),
        ),
        positionSourceProvider.overrideWithValue(fixes),
        routesRepositoryProvider.overrideWithValue(routes),
        speedLimitRepositoryProvider.overrideWithValue(_NoLimits()),
        textToSpeechProvider.overrideWithValue(tts),
        clockProvider.overrideWithValue(clock),
      ],
    )..listen(voiceGuidanceProvider, (_, _) {});
    container
        .read(navigationSessionProvider.notifier)
        .start(
          _route,
          destination: 'Suria KLCC',
          to: const Waypoint.place('suria'),
          mode: TravelMode.car,
        );
    await pumpEventQueue();
  });

  tearDown(() async {
    container.dispose();
    await fixes.controller.close();
  });

  /// One fix a second, stopping early once [until] holds.
  Future<void> drive(
    Iterable<LatLngPoint> points, {
    bool Function()? until,
  }) async {
    for (final p in points) {
      if (until?.call() ?? false) return;
      fixes.controller.add(
        GeoPosition(lat: p.lat, lng: p.lng, timestamp: clock.time),
      );
      await pumpEventQueue();
      clock.time = clock.time.add(const Duration(seconds: 1));
    }
  }

  NavSession session() => container.read(navigationSessionProvider)!;

  test('a missed turn triggers exactly one reroute', () async {
    final turn = _route.points[2]; // right onto Jalan Bangsar
    // Up to the turn on the route...
    await drive(_along(_route.points, metres: 786));
    expect(routes.calls, isEmpty, reason: 'on route so far');
    // ...then straight on past it, until the new route arrives (a driver
    // follows the new route from there; carrying on the wrong way would
    // rightly reroute again).
    await drive(
      _straightOn(_route.points[1], turn, 400),
      until: () => routes.calls.isNotEmpty,
    );

    expect(routes.calls, hasLength(1));
    final s = session();
    expect(s.route.via, 'Jalan Travers', reason: 'the new route is in use');
    expect(s.rerouting, isFalse);
    expect(s.missed?.instruction, 'Turn right onto Jalan Bangsar');
    expect(s.notice?.via, 'Jalan Travers');
    expect(
      tts.said.where((t) => t.startsWith('New route')),
      hasLength(1),
      reason: 'announced once',
    );

    // Following the new route raises no more reroutes.
    await drive(_along(s.route.points));
    expect(routes.calls, hasLength(1));
    expect(session().guidance!.arrived, isTrue);
  });

  test('asks from where you are when it gives up on the old route', () async {
    await drive(_along(_route.points, metres: 786));
    final missed = _straightOn(_route.points[1], _route.points[2], 400);
    await drive(missed, until: () => routes.calls.isNotEmpty);

    final from = routes.calls.single as WaypointAt;
    final where = missed.indexWhere(
      (p) => p.lat == from.lat && p.lng == from.lng,
    );
    expect(where, isNot(-1), reason: 'one of the missed-turn fixes');
    // Off by more than 50 m for 5 s: well into the missed stretch.
    expect(where, greaterThan(5));
  });

  test('if the new route fails, it keeps guiding and tries again', () async {
    routes.failWith = Exception('offline');
    await drive(_along(_route.points, metres: 786));
    await drive(_straightOn(_route.points[1], _route.points[2], 400));

    expect(routes.calls.length, greaterThan(1), reason: 'retried');
    expect(session().rerouting, isFalse);
    expect(session().route, _route, reason: 'still on the old route');
  });

  test('leaving the route mid-street is "You left the route"', () async {
    // 400 m into Jalan Bangsar, then off to the side.
    await drive(_along(_route.points, metres: 1200));
    final here = _along(_route.points, from: 1190, metres: 10).single;
    await drive([
      for (var m = 20; m <= 200; m += 20)
        (lat: here.lat, lng: here.lng - m / 111195.0),
    ], until: () => routes.calls.isNotEmpty);

    expect(routes.calls, hasLength(1));
    expect(session().missed, isNull);
  });

  test('the notice goes after 10 s or on OK', () async {
    await drive(_along(_route.points, metres: 786));
    await drive(
      _straightOn(_route.points[1], _route.points[2], 400),
      until: () => routes.calls.isNotEmpty,
    );
    expect(session().notice, isNotNull);

    container.read(navigationSessionProvider.notifier).dismissNotice();
    expect(session().notice, isNull);
  });

  group('OffRouteDetector', () {
    final t0 = DateTime(2026);
    DateTime at(int s) => t0.add(Duration(seconds: s));

    test('50 m off is not off; over 50 m for 5 s is, once', () {
      final d = OffRouteDetector();
      expect([
        for (var s = 0; s < 8; s++) d.update(50, at(s)),
      ], everyElement(false));

      final e = OffRouteDetector();
      final fired = [for (var s = 0; s <= 8; s++) e.update(60, at(s))];
      expect(fired, [
        false,
        false,
        false,
        false,
        false,
        true,
        false,
        false,
        false,
      ]);
    });

    test('a moment back on route resets the clock', () {
      final d = OffRouteDetector();
      final fired = [
        for (final (s, m) in [
          (0, 60.0),
          (1, 60.0),
          (2, 60.0),
          (3, 40.0),
          (4, 60.0),
          (5, 60.0),
          (6, 60.0),
          (7, 60.0),
          (8, 60.0),
          (9, 60.0),
        ])
          d.update(m, at(s)),
      ];
      expect(fired.indexOf(true), 9, reason: '5 s after coming off again');
    });

    test('rearm tries again after another 5 s', () {
      final d = OffRouteDetector();
      for (var s = 0; s <= 5; s++) {
        d.update(80, at(s));
      }
      d.rearm(at(6));
      expect(d.update(80, at(10)), isFalse);
      expect(d.update(80, at(11)), isTrue);
    });
  });
}
