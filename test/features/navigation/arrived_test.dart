import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:ctrlgo/app/app.dart';
import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/map/presentation/explore_screen.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/navigation/presentation/arrived_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/navigate_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/places/data/google_nearby_parking.dart';
import 'package:ctrlgo/features/places/domain/parking.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/saved/presentation/place_edit_screen.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
import '../../helpers/fake_location_permission_repository.dart';
import '../../helpers/fake_shares.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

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
  test('the replay arrives within 30 m of the destination', () async {
    SharedPreferences.setMockInitialValues({});
    final fixes = _Fixes();
    final clock = _Clock();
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
      ],
    );
    addTearDown(() async {
      container.dispose();
      await fixes.controller.close();
    });
    // Riverpod 3 pauses providers nobody listens to; in the app the
    // Navigate screen listens.
    container
      ..listen(navigationSessionProvider, (_, _) {})
      ..read(navigationSessionProvider.notifier).start(
        _route,
        destination: 'Suria KLCC',
        to: const Waypoint.place('suria'),
        mode: TravelMode.car,
      );
    final end = _route.points.last;

    double? arrivedAt; // metres from the destination at arrival
    var fixesBefore = 0;
    for (final p in _every10m(_route.points)) {
      fixes.controller.add(
        GeoPosition(lat: p.lat, lng: p.lng, timestamp: clock.time),
      );
      await pumpEventQueue();
      final s = container.read(navigationSessionProvider)!;
      if (s.arrivedAt != null) {
        arrivedAt = distanceMeters(p.lat, p.lng, end.lat, end.lng);
        break;
      }
      fixesBefore++;
      clock.time = clock.time.add(const Duration(seconds: 1));
    }

    expect(arrivedAt, isNotNull, reason: 'arrival was detected');
    expect(arrivedAt, lessThanOrEqualTo(30));
    expect(
      arrivedAt,
      greaterThan(20),
      reason: 'at the 30 m radius, not only on reaching the very end',
    );

    final s = container.read(navigationSessionProvider)!;
    expect(
      s.arrivedAt!.difference(s.startedAt),
      Duration(seconds: fixesBefore),
      reason: 'trip time runs from Start to arrival',
    );
    expect(
      s.drivenM,
      closeTo(7551 - arrivedAt!, 15),
      reason: 'distance driven is summed fix to fix',
    );
  });

  group('parking nearby', () {
    test('parses the closest car park and its distance', () {
      final spot = parseNearestParking(
        fixtureJson('places/nearby_parking_klcc.json'),
        3.158,
        101.7115,
      )!;
      expect(spot.name, 'Suria KLCC P1');
      expect(spot.placeId, 'fixture-suria-p1');
      expect(spot.distanceM, closeTo(134, 5));
      expect(walkMinutes(spot.distanceM), 2);
    });

    test('none found is null', () {
      expect(parseNearestParking(const {}, 3.1, 101.6), isNull);
    });

    test('asks for one car park, nearest first, within 500 m', () async {
      final adapter = _Adapter(fixtureJson('places/nearby_parking_klcc.json'));
      await GoogleNearbyParking(
        Dio()..httpClientAdapter = adapter,
        apiKey: 'k',
      ).nearest(3.158, 101.7115);

      final o = adapter.last!;
      expect(o.headers['X-Goog-FieldMask'], GoogleNearbyParking.fieldMask);
      final body = o.data as Map<String, dynamic>;
      expect(body['includedTypes'], ['parking']);
      expect(body['maxResultCount'], 1);
      expect(body['rankPreference'], 'DISTANCE');
      expect(
        (body['locationRestriction'] as Map)['circle'],
        containsPair('radius', 500.0),
      );
    });

    test('walkMinutes rounds up and is at least 1', () {
      expect(walkMinutes(10), 1);
      expect(walkMinutes(81), 2);
      expect(walkMinutes(160), 2);
    });
  });

  group('Arrived screen', () {
    Future<void> arrive(
      WidgetTester tester, {
      FakeShares? shares,
      bool signedIn = false,
    }) async {
      final fixes = StreamController<GeoPosition>.broadcast();
      addTearDown(fixes.close);
      await pumpApp(
        tester,
        positions: _Stream(fixes.stream),
        shares: shares,
        auth: signedIn
            ? FakeAuth(signedIn: const Account(uid: 'aisyah'))
            : null,
        profiles: signedIn
            ? FakeProfiles([
                const Profile(
                  uid: 'aisyah',
                  displayName: 'Aisyah Rahman',
                  username: 'aisyah.r',
                ),
              ])
            : null,
        friends: signedIn
            ? (FakeFriends([
                const Profile(
                  uid: 'aisyah',
                  displayName: 'Aisyah Rahman',
                  username: 'aisyah.r',
                ),
                const Profile(
                  uid: 'weijie',
                  displayName: 'Wei Jie Tan',
                  username: 'weijie.t',
                ),
              ])..friendships.add(pairId('aisyah', 'weijie')))
            : null,
      );
      ProviderScope.containerOf(tester.element(find.byType(CtrlGoApp)))
          .read(navigationSessionProvider.notifier)
          .start(
            _route,
            destination: 'Suria KLCC',
            to: const Waypoint.place('fixture-suria-klcc'),
            mode: TravelMode.car,
          );
      unawaited(
        GoRouter.of(tester.element(find.byType(ExploreScreen)))
            .push(navigatePath),
      );
      await tester.pumpAndSettle();
      // Two fixes on the last street, the second within 30 m.
      for (final (i, p) in [
        (lat: 3.1565, lng: 101.7095),
        (lat: 3.15786, lng: 101.71131),
      ].indexed) {
        fixes.add(
          GeoPosition(
            lat: p.lat,
            lng: p.lng,
            timestamp: DateTime.utc(2026).add(Duration(seconds: i)),
          ),
        );
        await tester.pumpAndSettle();
      }
    }

    testWidgets('sums up the trip and offers parking', (tester) async {
      await arrive(tester);

      expect(find.byType(ArrivedScreen), findsOneWidget);
      expect(find.text('You’ve arrived'), findsOneWidget);
      expect(find.text('Suria KLCC'), findsOneWidget);
      expect(find.text('TIME'), findsOneWidget);
      expect(find.text('DISTANCE'), findsOneWidget);
      expect(find.text('ARRIVED'), findsOneWidget);
      expect(find.text('Parking nearby'), findsOneWidget);
      expect(find.textContaining('Suria KLCC P1 · '), findsOneWidget);
    });

    testWidgets('Save place opens PlaceEdit filled in', (tester) async {
      await arrive(tester);

      await tester.tap(find.text('Save place'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceEditScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Suria KLCC',
      );
    });

    testWidgets('Done ends the drive and goes to Explore', (tester) async {
      await arrive(tester);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.byType(ExploreScreen), findsOneWidget);
      expect(
        ProviderScope.containerOf(tester.element(find.byType(CtrlGoApp)))
            .read(navigationSessionProvider),
        isNull,
      );
    });

    testWidgets('a trip share ends on arrival, and Arrived says so', (
      tester,
    ) async {
      final now = DateTime.now();
      final shares = FakeShares([
        Share(
          ownerId: 'aisyah',
          audienceIds: const ['weijie'],
          mode: ShareMode.eta,
          startsAt: now,
          expiresAt: now.add(const Duration(hours: 2)),
          destination: 'Suria KLCC',
          eta: now.add(const Duration(minutes: 18)),
          endsOnArrival: true,
        ),
      ]);
      await arrive(tester, shares: shares, signedIn: true);

      expect(find.byType(ArrivedScreen), findsOneWidget);
      expect(shares.byOwner, isEmpty);
      expect(
        find.text(
          'ETA sharing with Wei Jie Tan ended when you arrived. '
          'Your live location is no longer shared.',
        ),
        findsOneWidget,
      );
      // No "Sharing stopped" Undo: arriving isn't a mistake to undo.
      expect(find.text('Location sharing stopped'), findsNothing);
    });

    testWidgets('an ordinary share keeps going after arrival', (tester) async {
      final now = DateTime.now();
      final shares = FakeShares([
        Share(
          ownerId: 'aisyah',
          audienceIds: const ['weijie'],
          mode: ShareMode.live,
          startsAt: now,
          expiresAt: now.add(const Duration(hours: 2)),
        ),
      ]);
      await arrive(tester, shares: shares, signedIn: true);
      expect(shares.byOwner, isNotEmpty);
      expect(find.textContaining('ended when you arrived'), findsNothing);
    });

    testWidgets('renders in dark mode', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await arrive(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(ArrivedScreen), findsOneWidget);
    });
  });
}

class _Stream implements PositionSource {
  new(this.positions);
  @override
  final Stream<GeoPosition> positions;
}

class _Adapter implements HttpClientAdapter {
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
