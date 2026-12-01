import 'dart:convert';
import 'dart:typed_data';

import 'package:ctrlgo/features/navigation/data/google_roads_speed_limits.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

final _t0 = DateTime.utc(2026, 11, 30, 9);

/// Feeds [speeds] one second apart against a 60 km/h limit; returns the
/// speeding flag after each.
List<bool> _drive(SpeedingMonitor m, List<double> speeds, {int limit = 60}) => [
  for (final (i, s) in speeds.indexed)
    m.update(
      speedKmh: s,
      limitKmh: limit,
      now: _t0.add(Duration(seconds: i)),
    ),
];

void main() {
  group('SpeedingMonitor hysteresis', () {
    test('over by more than 5 for 3 s turns it on, not before', () {
      // 66 is over 60 + 5. On at the fourth reading: 3 s after the first.
      expect(_drive(SpeedingMonitor(), [66, 66, 66, 66]), [
        false,
        false,
        false,
        true,
      ]);
    });

    test('exactly 5 over is not speeding', () {
      expect(
        _drive(SpeedingMonitor(), [65, 65, 65, 65, 65]),
        everyElement(false),
      );
    });

    test('a needle wavering round the line never flickers on', () {
      expect(
        _drive(SpeedingMonitor(), [64, 66, 64, 66, 64, 66, 64, 66, 64]),
        everyElement(false),
      );
    });

    test('a short burst over does not count', () {
      // Over for 2 s, under for 1, over for 2: never 3 s in a row.
      expect(
        _drive(SpeedingMonitor(), [70, 70, 70, 60, 70, 70, 70]),
        everyElement(false),
      );
    });

    test('once on, wavering does not flicker it off', () {
      final flags = _drive(SpeedingMonitor(), [
        ...[70, 70, 70, 70], // on at the fourth
        64, 66, 64, 66, 64, 66, // dipping under, never for 3 s
      ]);
      expect(flags.skip(3), everyElement(true));
    });

    test('back under for 3 s turns it off', () {
      final flags = _drive(SpeedingMonitor(), [
        ...[70, 70, 70, 70], // on
        ...[55, 55, 55, 55], // off at the fourth reading under
      ]);
      expect(flags.sublist(4), [true, true, true, false]);
    });

    test('no limit or no speed clears it at once', () {
      final m = SpeedingMonitor();
      _drive(m, [70, 70, 70, 70]);
      expect(m.speeding, isTrue);
      expect(m.update(speedKmh: 70, limitKmh: null, now: _t0), isFalse);
      _drive(m, [70, 70, 70, 70]);
      expect(m.update(speedKmh: null, limitKmh: 60, now: _t0), isFalse);
    });
  });

  group('SpeedLimitProfile', () {
    final p = SpeedLimitProfile([
      (alongM: 0, kmh: 50),
      (alongM: 800, kmh: 60),
      (alongM: 1500, kmh: null),
    ]);

    test('the last sample at or before you', () {
      expect(p.at(0), 50);
      expect(p.at(799), 50);
      expect(p.at(800), 60);
      expect(p.at(1499), 60);
    });

    test('unknown stretches and before the start have none', () {
      expect(p.at(1600), isNull);
      expect(SpeedLimitProfile.empty.at(100), isNull);
    });
  });

  group('Roads API', () {
    final route = parseRoutes(fixtureJson('routes/car_bangsar_south_klcc.json'))
        .first;

    test('samples every 150 m plus the end, at most 100', () {
      final samples = sampleAlong(route, spacingM: 150);
      expect(samples, hasLength(52));
      expect(samples[1].alongM, closeTo(150, 0.01));
      expect(samples.last.alongM, closeTo(7551.2, 0.1));

      final long = sampleAlong(route, spacingM: 10);
      expect(long.length, lessThanOrEqualTo(GoogleRoadsSpeedLimits.maxPoints));
    });

    test('limits along the demo drive, road by road', () {
      final profile = parseSpeedLimits(
        fixtureJson('roads/speed_limits_bangsar_south_klcc.json'),
        sampleAlong(route, spacingM: 150),
      );
      expect(profile.at(100), 50, reason: 'Jalan Kerinchi');
      expect(profile.at(460), 50, reason: 'an unsnapped sample is skipped');
      expect(profile.at(900), 60, reason: 'Jalan Bangsar');
      expect(profile.at(5450), 70, reason: 'Jalan Syed Putra');
      expect(profile.at(7000), 50, reason: 'Jalan Sultan Ismail');
    });

    test('asks once with every sample, in km/h', () async {
      final adapter = _Adapter(
        fixtureJson('roads/speed_limits_bangsar_south_klcc.json'),
      );
      final repo = GoogleRoadsSpeedLimits(
        Dio()..httpClientAdapter = adapter,
        apiKey: 'test-key',
      );
      final profile = await repo.limitsAlong(route);

      final q = adapter.requests.single.queryParameters;
      expect((q['path'] as String).split('|'), hasLength(52));
      expect(q['units'], 'KPH');
      expect(q['key'], 'test-key');
      expect(profile.at(900), 60);
    });

    test('a failed request means no limits, not an error', () async {
      final repo = GoogleRoadsSpeedLimits(
        Dio()..httpClientAdapter = _Adapter(const {}, status: 403),
        apiKey: 'k',
      );
      final profile = await repo.limitsAlong(route);
      expect(profile.at(900), isNull);
    });

    test('a route too short to sample has none', () async {
      final repo = GoogleRoadsSpeedLimits(Dio(), apiKey: 'k');
      final profile = await repo.limitsAlong(
        const RouteOption(
          duration: Duration.zero,
          typicalDuration: Duration.zero,
          distanceM: 0,
          points: [],
        ),
      );
      expect(profile.at(0), isNull);
    });
  });
}

class _Adapter implements HttpClientAdapter {
  new(this.body, {this.status = 200});

  final Map<String, dynamic> body;
  final int status;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
