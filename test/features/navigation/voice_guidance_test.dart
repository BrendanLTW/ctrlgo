import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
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

/// Records what it was asked to say.
class _FakeTts implements TextToSpeech {
  final said = <String>[];
  int stops = 0;

  @override
  Future<void> speak(String text) async => said.add(text);

  @override
  Future<void> stop() async => stops++;
}

class _Fixes implements PositionSource {
  final controller = StreamController<GeoPosition>.broadcast();

  @override
  Stream<GeoPosition> get positions => controller.stream;
}

final RouteOption _route = parseRoutes(
  fixtureJson('routes/car_bangsar_south_klcc.json'),
).first;

/// Fixes every [stepM] metres along [route], as a steady drive would give.
List<GeoPosition> _drive(RouteOption route, {double stepM = 25}) {
  final out = <GeoPosition>[];
  var carry = 0.0;
  for (var i = 0; i + 1 < route.points.length; i++) {
    final (a, b) = (route.points[i], route.points[i + 1]);
    final len = distanceMeters(a.lat, a.lng, b.lat, b.lng);
    for (var d = carry; d < len; d += stepM) {
      final t = d / len;
      out.add(
        GeoPosition(
          lat: a.lat + (b.lat - a.lat) * t,
          lng: a.lng + (b.lng - a.lng) * t,
          timestamp: DateTime.utc(2026),
        ),
      );
    }
    carry = (carry - len) % stepM;
  }
  final end = route.points.last;
  return out..add(
    GeoPosition(lat: end.lat, lng: end.lng, timestamp: DateTime.utc(2026)),
  );
}

Future<({ProviderContainer container, _FakeTts tts, _Fixes fixes})> _setUp({
  bool muted = false,
}) async {
  SharedPreferences.setMockInitialValues({VoiceMuted.key: muted});
  final prefs = await SharedPreferences.getInstance();
  final tts = _FakeTts();
  final fixes = _Fixes();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      locationPermissionRepositoryProvider.overrideWithValue(
        FakeLocationPermissionRepository(LocationAccess.whileUsing),
      ),
      positionSourceProvider.overrideWithValue(fixes),
      textToSpeechProvider.overrideWithValue(tts),
    ],
  );
  addTearDown(() async {
    container.dispose();
    await fixes.controller.close();
  });
  // Keep voice guidance alive, as the Navigate screen does.
  container.listen(voiceGuidanceProvider, (_, _) {});
  container
      .read(navigationSessionProvider.notifier)
      .start(
        _route,
        destination: 'Suria KLCC',
        to: const Waypoint.place('suria'),
        mode: TravelMode.car,
      );
  await pumpEventQueue();
  return (container: container, tts: tts, fixes: fixes);
}

void main() {
  test('says each prompt once, at 500 m, 200 m and the turn', () async {
    final (:container, :tts, :fixes) = await _setUp();

    // What was said, and how far from the manoeuvre it was said.
    final heard = <(String, double)>[];
    for (final fix in _drive(_route)) {
      fixes.controller.add(fix);
      await pumpEventQueue();
      if (tts.said.length > heard.length) {
        final g = container.read(navigationSessionProvider)!.guidance!;
        heard.add((tts.said.last, g.toNextM));
      }
    }

    const turns = [
      'turn right onto Jalan Bangsar',
      'keep left onto Jalan Travers',
      'turn right onto Jalan Tun Sambanthan',
      'turn left onto Jalan Syed Putra',
      'turn right onto Jalan Sultan Ismail',
      'turn left onto Jalan Ampang',
    ];
    String cap(String s) => s[0].toUpperCase() + s.substring(1);
    expect(heard.map((h) => h.$1), [
      for (final t in turns) ...[
        'In 500 metres, $t',
        'In 200 metres, $t',
        cap(t),
      ],
      // Just past the Ampang turn the destination is only 278 m on.
      'In 300 metres, arrive at Suria KLCC',
      'In 200 metres, arrive at Suria KLCC',
      "You've arrived at Suria KLCC",
    ]);

    // Timing: each heads-up within one 25 m fix of its threshold, each
    // "now" within 30 m of the turn.
    for (final (text, toNext) in heard) {
      if (text.startsWith('In 500')) {
        expect(toNext, inInclusiveRange(475, 500), reason: text);
      } else if (text.startsWith('In 200')) {
        expect(toNext, inInclusiveRange(175, 200), reason: text);
      } else if (text.startsWith('In 300')) {
        expect(toNext, inInclusiveRange(250, 300), reason: text);
      } else if (!text.startsWith('You')) {
        expect(toNext, lessThanOrEqualTo(30), reason: text);
      }
    }
  });

  test('muted says nothing, and the choice is saved', () async {
    final (:container, :tts, :fixes) = await _setUp(muted: true);

    for (final fix in _drive(_route).take(40)) {
      fixes.controller.add(fix);
      await pumpEventQueue();
    }
    expect(tts.said, isEmpty);

    await container.read(voiceMutedProvider.notifier).toggle();
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getBool(VoiceMuted.key), isFalse);
    await container.read(voiceMutedProvider.notifier).toggle();
    expect(prefs.getBool(VoiceMuted.key), isTrue);
    expect(tts.stops, greaterThan(0), reason: 'muting cuts speech off');
  });

  test('ending the drive stops speech', () async {
    final (:container, :tts, fixes: _) = await _setUp();
    container.read(navigationSessionProvider.notifier).end();
    await pumpEventQueue();
    expect(tts.stops, 1);
  });

  group('VoicePrompter', () {
    final engine = GuidanceEngine(_route);
    final drive = _drive(_route);
    GuidanceState at(int i) => engine.update(drive[i], now: DateTime(2026));

    test('starting already close says one heads-up, not two', () {
      final p = VoicePrompter();
      // About 150 m before the first turn (786 m from the start).
      final g = GuidanceEngine(_route).update(drive[25], now: DateTime(2026));
      expect(g.toNextM, inInclusiveRange(100, 200));

      final prompt = p.update(g);
      expect(prompt?.moment, PromptMoment.approaching);
      expect(prompt?.metres, roundForSpeech(g.toNextM));
      expect(p.update(g), isNull, reason: 'and not again');
    });

    test('nothing far from a manoeuvre', () {
      expect(VoicePrompter().update(at(0)), isNull);
    });

    test('roundForSpeech', () {
      expect(roundForSpeech(478), 500);
      expect(roundForSpeech(278), 300);
      expect(roundForSpeech(163), 150);
      expect(roundForSpeech(84), 80);
    });
  });
}
