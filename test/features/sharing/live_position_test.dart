import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 1, 1, 41);
  GeoPosition at(int seconds, {double lat = 3.111}) => GeoPosition(
    lat: lat,
    lng: 101.666,
    timestamp: t0.add(Duration(seconds: seconds)),
  );
  // ~0.00045° of latitude is 50 m.
  const moved = 3.111 + 0.00045;

  group('Balanced throttle', () {
    test('publishes the first fix', () {
      expect(PublishThrottle().offer(at(0)), isTrue);
    });

    test('at most every 30 s, even while moving', () {
      final t = PublishThrottle()..offer(at(0));
      expect(t.offer(at(10, lat: moved)), isFalse);
      expect(t.offer(at(29, lat: moved)), isFalse);
      expect(t.offer(at(30, lat: moved)), isTrue);
    });

    test('paused when still, apart from a 5-minute heartbeat', () {
      final t = PublishThrottle()..offer(at(0));
      for (var s = 30; s < 300; s += 30) {
        expect(t.offer(at(s, lat: 3.11105)), isFalse, reason: '$s s');
      }
      expect(t.offer(at(300)), isTrue);
    });

    test('moving is measured from the last published fix', () {
      final t = PublishThrottle()..offer(at(0));
      // Creeping 10 m at a time never counts as moving...
      expect(t.offer(at(30, lat: 3.11109)), isFalse);
      // ...until it adds up to 25 m from where we last published.
      expect(t.offer(at(60, lat: 3.11125)), isTrue);
    });
  });

  test('a position is stale after 10 minutes', () {
    final p = LivePosition(
      ownerId: 'aisyah',
      lat: 3.111,
      lng: 101.666,
      accuracyM: 8,
      updatedAt: t0,
    );
    expect(p.isStaleAt(t0.add(const Duration(minutes: 10))), isFalse);
    expect(p.isStaleAt(t0.add(const Duration(minutes: 11))), isTrue);
  });
}
