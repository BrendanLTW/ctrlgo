import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/routes/domain/cached_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/polyline.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/domain/travel_time_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Clock implements Clock {
  DateTime time = DateTime.utc(2026, 11, 30, 9);

  @override
  DateTime now() => time;
}

class _Routes implements RoutesRepository {
  int calls = 0;
  Exception? failWith;
  Duration answer = const Duration(minutes: 18);

  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
    RoutePrefs prefs = const RoutePrefs(),
  }) async {
    calls++;
    if (failWith case final e?) throw e;
    return [
      RouteOption(
        duration: answer,
        typicalDuration: answer,
        distanceM: 7000,
        points: const [],
      ),
    ];
  }
}

void main() {
  group('decodePolyline', () {
    test("Google's documented example", () {
      // https://developers.google.com/maps/documentation/utilities/polylinealgorithm
      final points = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
      expect(points, [
        (lat: 38.5, lng: -120.2),
        (lat: 40.7, lng: -120.95),
        (lat: 43.252, lng: -126.453),
      ]);
    });

    test('empty is no points', () => expect(decodePolyline(''), isEmpty));

    test('a truncated string is an error, not a wrong point', () {
      expect(() => decodePolyline('_p~iF~ps|U_'), throwsFormatException);
    });
  });

  group('CachedRoutesRepository', () {
    late _Routes inner;
    late _Clock clock;
    late CachedRoutesRepository cached;

    setUp(() {
      inner = _Routes();
      clock = _Clock();
      cached = CachedRoutesRepository(inner, clock);
    });

    Future<void> ask({
      Waypoint from = const Waypoint.at(3.1105, 101.6660),
      Waypoint to = const Waypoint.place('suria'),
      TravelMode mode = TravelMode.car,
      RoutePrefs prefs = const RoutePrefs(),
    }) => cached.routes(from: from, to: to, mode: mode, prefs: prefs);

    test('different avoid settings are different trips', () async {
      await ask();
      await ask(prefs: const RoutePrefs(avoidTolls: true));
      await ask(prefs: const RoutePrefs(avoidTolls: true));
      expect(inner.calls, 2);
    });

    test('the same trip within 60 s is one request', () async {
      await ask();
      clock.time = clock.time.add(const Duration(seconds: 59));
      await ask();
      expect(inner.calls, 1);
    });

    test('after 60 s it asks again', () async {
      await ask();
      clock.time = clock.time.add(const Duration(seconds: 60));
      await ask();
      expect(inner.calls, 2);
    });

    test('GPS drift still hits the cache, even across a grid line', () async {
      // 3.11051 and 3.11049 would round to different 0.001° cells.
      await ask(from: const Waypoint.at(3.11051, 101.66603));
      await ask(from: const Waypoint.at(3.11049, 101.66598));
      expect(inner.calls, 1);
    });

    test('a start over 100 m away is a new request', () async {
      await ask(); // starts at 3.1105, 101.6660
      await ask(from: const Waypoint.at(3.1115, 101.6660)); // ~111 m north
      expect(inner.calls, 2);
    });

    test('another mode, destination or start is another request', () async {
      await ask();
      await ask(mode: TravelMode.walk);
      await ask(to: const Waypoint.place('pavilion'));
      await ask(from: const Waypoint.at(3.1200, 101.6720));
      expect(inner.calls, 4);
    });

    test('failures are not cached', () async {
      inner.failWith = Exception('offline');
      await expectLater(ask(), throwsException);
      inner.failWith = null;
      await ask();
      expect(inner.calls, 2);
    });
  });

  group('RoutesTravelTime', () {
    final here = GeoPosition(
      lat: 3.1105,
      lng: 101.666,
      timestamp: DateTime.utc(2026),
    );

    test('is the recommended car route time', () async {
      final routes = _Routes();
      final t = await RoutesTravelTime(routes)
          .drivingTime(from: here, to: (lat: 3.158, lng: 101.712));
      expect(t, const Duration(minutes: 18));
    });

    test('is null when routing fails', () async {
      final routes = _Routes()..failWith = Exception('offline');
      final t = await RoutesTravelTime(routes)
          .drivingTime(from: here, to: (lat: 3.158, lng: 101.712));
      expect(t, isNull);
    });
  });

  group('distanceMeters', () {
    test('Bangsar South to KLCC is about 7.3 km as the crow flies', () {
      expect(
        distanceMeters(3.1105, 101.6660, 3.1580, 101.7115),
        closeTo(7300, 150),
      );
    });

    test('0.001° of latitude is about 111 m', () {
      expect(distanceMeters(3.1105, 101.666, 3.1115, 101.666), closeTo(111, 1));
    });

    test('the same point is 0', () {
      expect(distanceMeters(3.1, 101.6, 3.1, 101.6), 0);
    });
  });
}
