import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_location_permission_repository.dart';
import '../../helpers/fake_shares.dart';
import '../../helpers/fixtures.dart';

final RouteOption _route = parseRoutes(
  fixtureJson('routes/car_bangsar_south_klcc.json'),
).first;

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

/// Every 10 m along the route, from start to the very end.
List<LatLngPoint> _every10m(List<LatLngPoint> pts) {
  final out = <LatLngPoint>[];
  for (var i = 0; i + 1 < pts.length; i++) {
    final (a, b) = (pts[i], pts[i + 1]);
    final len = distanceMeters(a.lat, a.lng, b.lat, b.lng);
    for (var d = 0.0; d < len; d += 10) {
      out.add((
        lat: a.lat + (b.lat - a.lat) * d / len,
        lng: a.lng + (b.lng - a.lng) * d / len,
      ));
    }
  }
  return out..add(pts.last);
}

void main() {
  test('the drive replay ends the ETA share at arrival', () async {
    SharedPreferences.setMockInitialValues({});
    final fixes = _Fixes();
    final clock = _Clock();
    final eta = clock.time.add(_route.duration);
    final shares = FakeShares([
      Share(
        ownerId: 'aisyah',
        audienceIds: const ['weijie'],
        mode: ShareMode.eta,
        startsAt: clock.time,
        expiresAt: tripShareExpiry(eta, clock.time),
        destination: 'Suria KLCC',
        eta: eta,
        endsOnArrival: true,
      ),
    ]);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        locationPermissionRepositoryProvider.overrideWithValue(
          FakeLocationPermissionRepository(LocationAccess.whileUsing),
        ),
        positionSourceProvider.overrideWithValue(fixes),
        speedLimitRepositoryProvider.overrideWithValue(_NoLimits()),
        clockProvider.overrideWithValue(clock),
        authRepositoryProvider.overrideWithValue(
          FakeAuth(signedIn: const Account(uid: 'aisyah')),
        ),
        profileRepositoryProvider.overrideWithValue(
          FakeProfiles([
            const Profile(
              uid: 'aisyah',
              displayName: 'Aisyah Rahman',
              username: 'aisyah.r',
            ),
          ]),
        ),
        shareRepositoryProvider.overrideWithValue(shares),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await fixes.controller.close();
    });
    // In the app, CtrlGoApp listens to both; Riverpod 3 pauses the rest.
    container
      ..listen(navigationSessionProvider, (_, _) {})
      ..listen(tripShareProvider, (_, _) {});
    await pumpEventQueue();
    container
        .read(navigationSessionProvider.notifier)
        .start(
          _route,
          destination: 'Suria KLCC',
          to: const Waypoint.place('suria'),
          mode: TravelMode.car,
        );

    var arrived = false;
    // Replayed at walking pace (1 s per 10 m), so the drive runs far
    // behind the route's ETA: it gets pushed back as the trip goes.
    for (final p in _every10m(_route.points)) {
      fixes.controller.add(
        GeoPosition(lat: p.lat, lng: p.lng, timestamp: clock.time),
      );
      await pumpEventQueue();
      if (container.read(navigationSessionProvider)!.arrivedAt != null) {
        arrived = true;
        break;
      }
      expect(
        shares.byOwner,
        isNotEmpty,
        reason: 'the share runs until arrival',
      );
      clock.time = clock.time.add(const Duration(seconds: 1));
    }

    expect(arrived, isTrue);
    expect(shares.byOwner, isEmpty, reason: 'arrival stops the share');
    expect(container.read(tripShareProvider)?.audienceIds, ['weijie']);
    expect(
      shares.etaUpdates,
      isNotEmpty,
      reason: 'the audience saw the ETA move',
    );
    expect(
      shares.etaUpdates.length,
      lessThan(60),
      reason: 'only changes of a minute or more are sent',
    );
  });
}
