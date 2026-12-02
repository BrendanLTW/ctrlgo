import 'dart:convert';
import 'dart:typed_data';

import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

class _FixtureAdapter implements HttpClientAdapter {
  new(this.body);

  final Map<String, dynamic> body;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _from = Waypoint.at(3.1105, 101.6660);
const _to = Waypoint.place('fixture-suria-klcc');

void main() {
  group('car fixture', () {
    late List<RouteOption> routes;

    setUpAll(() {
      routes = parseRoutes(fixtureJson('routes/car_bangsar_south_klcc.json'));
    });

    test('three options, recommended first', () {
      expect(routes.map((r) => r.via), [
        'Jalan Syed Putra',
        'Federal Hwy',
        'Jalan Tun Razak',
      ]);
      expect(routes.map((r) => r.recommended), [true, false, false]);
    });

    test('times, distance and delay', () {
      final r = routes.first;
      expect(r.duration, const Duration(minutes: 18));
      expect(r.typicalDuration, const Duration(minutes: 14));
      expect(r.delay, const Duration(minutes: 4));
      expect(r.distanceM, 7551);
    });

    test('steps, each pinned to where it starts on the polyline', () {
      final steps = routes.first.steps;
      expect(steps.map((s) => s.maneuver), [
        Maneuver.depart,
        Maneuver.turnRight,
        Maneuver.slightLeft,
        Maneuver.turnRight,
        Maneuver.turnLeft,
        Maneuver.turnRight,
        Maneuver.turnLeft,
      ]);
      expect(steps.map((s) => s.startIndex), [0, 2, 5, 7, 10, 13, 15]);
      expect(steps[1].instruction, 'Turn right onto Jalan Bangsar');
      expect(steps[1].distanceM, 1905);
      expect(routes[1].steps, isEmpty, reason: 'alternatives have none here');
    });

    test('decodes the polyline into points', () {
      final r = routes.first;
      expect(r.points, hasLength(17));
      expect(r.points.first.lat, closeTo(3.1105, 1e-5));
      expect(r.points.first.lng, closeTo(101.6660, 1e-5));
      expect(r.points.last.lat, closeTo(3.1580, 1e-5));
    });

    test('traffic segments by polyline index', () {
      expect(routes.first.traffic, [
        (start: 0, end: 6, level: TrafficLevel.clear),
        (start: 6, end: 10, level: TrafficLevel.moderate),
        (start: 10, end: 16, level: TrafficLevel.clear),
      ]);
      expect(routes[1].traffic[1], (
        start: 2,
        end: 5,
        level: TrafficLevel.heavy,
      ));
    });

    test('worst traffic per route, for the card dot', () {
      expect(routes.map((r) => r.worstTraffic), [
        TrafficLevel.moderate,
        TrafficLevel.heavy,
        TrafficLevel.clear,
      ]);
    });
  });

  test('walk fixture: one route, no traffic, typical = actual', () {
    final routes = parseRoutes(
      fixtureJson('routes/walk_bangsar_south_klcc.json'),
    );

    expect(routes, hasLength(1));
    final walk = routes.single;
    expect(walk.duration, const Duration(minutes: 72));
    expect(walk.typicalDuration, walk.duration);
    expect(walk.delay, Duration.zero);
    expect(walk.traffic, isEmpty);
    expect(walk.worstTraffic, TrafficLevel.clear);
  });

  test('never more than three, and empty is fine', () {
    final four = {
      'routes': [
        for (var i = 0; i < 4; i++) {'duration': '${60 * (i + 1)}s'},
      ],
    };
    expect(parseRoutes(four), hasLength(3));
    expect(parseRoutes(const {}), isEmpty);
  });

  group('request', () {
    late _FixtureAdapter adapter;
    late GoogleRoutesRepository repo;

    setUp(() {
      adapter = _FixtureAdapter(
        fixtureJson('routes/car_bangsar_south_klcc.json'),
      );
      repo = GoogleRoutesRepository(
        Dio()..httpClientAdapter = adapter,
        apiKey: 'test-key',
        appHeaders: const {'X-Android-Package': 'app.ctrlgo'},
      );
    });

    test('car asks for traffic and alternatives', () async {
      await repo.routes(from: _from, to: _to, mode: TravelMode.car);

      final o = adapter.last!;
      expect(o.uri.toString(), GoogleRoutesRepository.url);
      expect(o.headers['X-Goog-Api-Key'], 'test-key');
      expect(o.headers['X-Goog-FieldMask'], GoogleRoutesRepository.fieldMask);
      expect(o.headers['X-Android-Package'], 'app.ctrlgo');
      final body = o.data as Map<String, dynamic>;
      expect(body['travelMode'], 'DRIVE');
      expect(body['routingPreference'], 'TRAFFIC_AWARE');
      expect(body['extraComputations'], ['TRAFFIC_ON_POLYLINE']);
      expect(body['computeAlternativeRoutes'], isTrue);
      expect(body['origin'], {
        'location': {
          'latLng': {'latitude': 3.1105, 'longitude': 101.6660},
        },
      });
      expect(body['destination'], {'placeId': 'fixture-suria-klcc'});
    });

    test('walk leaves traffic and avoidances out', () async {
      await repo.routes(
        from: _from,
        to: _to,
        mode: TravelMode.walk,
        prefs: const RoutePrefs(avoidTolls: true),
      );

      final body = adapter.last!.data as Map<String, dynamic>;
      expect(body['travelMode'], 'WALK');
      expect(body.containsKey('routingPreference'), isFalse);
      expect(body.containsKey('extraComputations'), isFalse);
      expect(body.containsKey('routeModifiers'), isFalse);
    });

    test('motorcycle is two-wheeler, with traffic', () async {
      await repo.routes(from: _from, to: _to, mode: TravelMode.motorcycle);

      final body = adapter.last!.data as Map<String, dynamic>;
      expect(body['travelMode'], 'TWO_WHEELER');
      expect(body['routingPreference'], 'TRAFFIC_AWARE');
    });

    test('avoid flags reach the request', () async {
      await repo.routes(
        from: _from,
        to: _to,
        mode: TravelMode.car,
        prefs: const RoutePrefs(avoidTolls: true, avoidFerries: true),
      );

      final body = adapter.last!.data as Map<String, dynamic>;
      expect(body['routeModifiers'], {
        'avoidTolls': true,
        'avoidHighways': false,
        'avoidFerries': true,
      });
    });

    test('asks for warnings, where the toll flag comes from', () {
      expect(GoogleRoutesRepository.fieldMask, contains('routes.warnings'));
    });
  });

  // Recorded live (2026-12-02) with the same request and field mask: see
  // test_fixtures/README.md.
  group('recorded Malaysia responses', () {
    List<RouteOption> fixture(String name) =>
        parseRoutes(fixtureJson('routes/$name.json'));

    test('car routes are flagged as using tolls', () {
      final car = fixture('car_recorded_bangsar_south_klcc');
      expect(car, hasLength(3));
      expect(car.every((r) => r.hasTolls), isTrue);
    });

    test('motorcycle routes have none, and differ from the car', () {
      final moto = fixture('motorcycle_bangsar_south_klcc');
      final car = fixture('car_recorded_bangsar_south_klcc');
      expect(moto, hasLength(3));
      expect(moto.any((r) => r.hasTolls), isFalse);
      expect(
        moto.map((r) => r.via).toSet(),
        isNot(car.map((r) => r.via).toSet()),
      );
    });

    test('Avoid tolls changes the routes, but Google still flags tolls', () {
      final plain = fixture('car_recorded_bangsar_south_klcc');
      final avoid = fixture('car_avoid_tolls_bangsar_south_klcc');
      // Different options come back...
      expect(
        avoid.map((r) => (r.via, r.distanceM)).toSet(),
        isNot(plain.map((r) => (r.via, r.distanceM)).toSet()),
      );
      expect(
        avoid.first.duration,
        greaterThan(plain.first.duration),
        reason: 'avoiding costs time',
      );
      // ...yet every one still has tolls in Malaysia, which is why the app
      // shows a tag and a note rather than promising RM 0.00.
      expect(avoid.every((r) => r.hasTolls), isTrue);
    });

    test('a route with no warnings has no tolls', () {
      expect(fixture('car_bangsar_south_klcc').any((r) => r.hasTolls), isFalse);
    });
  });
}
