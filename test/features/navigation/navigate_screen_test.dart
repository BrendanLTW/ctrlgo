import 'dart:async';

import 'package:ctrlgo/app/app.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/map/presentation/explore_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/guidance_widgets.dart';
import 'package:ctrlgo/features/navigation/presentation/navigate_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../helpers/fake_routes.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

class _FixedClock implements Clock {
  @override
  DateTime now() => DateTime(2026, 11, 30, 9, 41);
}

final RouteOption _route = parseRoutes(
  fixtureJson('routes/car_bangsar_south_klcc.json'),
).first;

/// A fix 8 m off Jalan Travers, 295 m before "Turn left onto Jalan Syed
/// Putra" (checkpoint 7 of the guidance replay), heading north-east at
/// 48 km/h.
GeoPosition _fix({double lat = 3.1420473, double lng = 101.6946957}) =>
    GeoPosition(
      lat: lat,
      lng: lng,
      timestamp: DateTime.utc(2026),
      headingDeg: 40,
      speedKmh: 48,
    );

/// Opens Navigate on the car route directly, as Start would.
Future<void> navigateFixture(
  WidgetTester tester, {
  PositionSource? positions,
  Brightness brightness = Brightness.light,
}) async {
  await pumpApp(
    tester,
    brightness: brightness,
    clock: _FixedClock(),
    positions:
        positions ??
        SimulatedPositionSource.of([_fix()], clock: const SystemClock()),
  );
  ProviderScope.containerOf(tester.element(find.byType(CtrlGoApp)))
      .read(navigationSessionProvider.notifier)
      .start(
        _route,
        destination: 'Suria KLCC',
        to: const Waypoint.place('suria'),
        mode: TravelMode.car,
      );
  unawaited(
    GoRouter.of(tester.element(find.byType(ExploreScreen))).push(navigatePath),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('banner, Then strip, speed and arrival time', (tester) async {
    await navigateFixture(tester);

    expect(find.text('Turn left onto Jalan Syed Putra'), findsOneWidget);
    expect(
      find.textContaining('300', findRichText: true),
      findsOneWidget,
      reason: '295 m, rounded to 10',
    );
    expect(find.text('Jalan Sultan Ismail'), findsOneWidget, reason: 'Then');
    expect(find.text('48'), findsOneWidget);
    // 2.59 km of 7.55 km left of an 18 min drive: about 6 min.
    // intl puts a narrow no-break space before AM; any space will do here.
    expect(
      find.textContaining(RegExp(r'9:47\sAM'), findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('6 min', findRichText: true), findsOneWidget);
  });

  testWidgets('End returns to Explore and ends the drive', (tester) async {
    await navigateFixture(tester);

    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigateScreen), findsNothing);
    expect(find.byType(ExploreScreen), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CtrlGoApp)),
    );
    expect(container.read(navigationSessionProvider), isNull);
  });

  testWidgets('Start on Routes begins navigating that route', (tester) async {
    await pumpApp(
      tester,
      positions: SimulatedPositionSource.of([
        _fix(),
      ], clock: const SystemClock()),
    );
    unawaited(
      GoRouter.of(tester.element(find.byType(ExploreScreen))).push(
        const RouteDestination('Suria KLCC', WaypointPlace('suria')).location,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RoutesScreen), findsOneWidget);

    await tester.tap(find.text('Start · 18 min'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigateScreen), findsOneWidget);
    expect(find.byType(TurnBanner), findsOneWidget);
  });

  testWidgets('the banner follows the drive', (tester) async {
    final fixes = StreamController<GeoPosition>.broadcast();
    addTearDown(fixes.close);
    await navigateFixture(tester, positions: _Stream(fixes.stream));
    expect(find.text('Waiting for GPS…'), findsOneWidget);

    fixes.add(_fix(lat: 3.1122398, lng: 101.6656787)); // checkpoint 2
    await tester.pumpAndSettle();
    expect(find.text('Turn right onto Jalan Bangsar'), findsOneWidget);

    fixes.add(_fix(lat: 3.1178228, lng: 101.6679648)); // checkpoint 4
    await tester.pumpAndSettle();
    expect(find.text('Keep left onto Jalan Travers'), findsOneWidget);

    fixes.add(_fix(lat: 3.1579825, lng: 101.7113567)); // checkpoint 10
    await tester.pumpAndSettle();
    // Within 30 m: Navigate hands over to the Arrived summary.
    expect(find.byType(NavigateScreen), findsNothing);
    expect(find.text('You’ve arrived'), findsOneWidget);
  });

  testWidgets('the camera follows you, heading up', (tester) async {
    await navigateFixture(tester);

    final camera = fakeMaps.cameraUpdates.last.toJson() as List<Object?>;
    final position = camera[1]! as Map<Object?, Object?>;
    expect(position['bearing'], 40);
    expect(position['zoom'], 17);
  });

  testWidgets('route already travelled is drawn apart from the rest', (
    tester,
  ) async {
    await navigateFixture(tester);

    final ids = tester
        .widget<GoogleMap>(find.byType(GoogleMap))
        .polylines
        .map((p) => p.polylineId.value);
    expect(ids, containsAll(['done', 'ahead', 'ahead-casing']));
  });

  testWidgets('limit sign shows; 3 s over turns the badge red', (tester) async {
    final fixes = StreamController<GeoPosition>.broadcast();
    addTearDown(fixes.close);
    final clock = _StepClock();
    await pumpApp(tester, clock: clock, positions: _Stream(fixes.stream));
    ProviderScope.containerOf(tester.element(find.byType(CtrlGoApp)))
        .read(navigationSessionProvider.notifier)
        .start(
          _route,
          destination: 'Suria KLCC',
          to: const Waypoint.place('suria'),
          mode: TravelMode.car,
        );
    unawaited(
      GoRouter.of(tester.element(find.byType(ExploreScreen)))
          .push(navigatePath),
    );
    await tester.pumpAndSettle();

    // On Jalan Bangsar (limit 60) at 72 km/h, a fix each second. Each has
    // its own timestamp, as real fixes do: identical values wouldn't reach
    // the session (Riverpod skips a value equal to the last).
    for (var s = 0; s < 4; s++) {
      fixes.add(
        GeoPosition(
          lat: 3.1178228,
          lng: 101.6679648,
          timestamp: DateTime.utc(2026).add(Duration(seconds: s)),
          speedKmh: 72,
        ),
      );
      await tester.pumpAndSettle();
      if (s < 3) expect(find.text('Slow down'), findsNothing, reason: '$s s');
      clock.time = clock.time.add(const Duration(seconds: 1));
    }

    expect(find.byType(LimitSign), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('Slow down'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Slow down: 72 kilometres an hour, limit 60'),
      findsOneWidget,
    );
  });

  testWidgets('NavReroute: Rerouting…, then the new route card', (
    tester,
  ) async {
    final fixes = StreamController<GeoPosition>.broadcast();
    addTearDown(fixes.close);
    final clock = _StepClock();
    final hold = Completer<void>();
    final routes = FixtureRoutesRepository()..hold = hold;
    await pumpApp(
      tester,
      clock: clock,
      routes: routes,
      positions: _Stream(fixes.stream),
    );
    ProviderScope.containerOf(tester.element(find.byType(CtrlGoApp)))
        .read(navigationSessionProvider.notifier)
        .start(
          _route,
          destination: 'Suria KLCC',
          to: const Waypoint.place('suria'),
          mode: TravelMode.car,
        );
    unawaited(
      GoRouter.of(tester.element(find.byType(ExploreScreen)))
          .push(navigatePath),
    );
    await tester.pumpAndSettle();

    // 150 m west of the start, a fix a second, for 6 s.
    for (var s = 0; s <= 6; s++) {
      fixes.add(
        GeoPosition(
          lat: 3.1105,
          lng: 101.66465,
          timestamp: DateTime.utc(2026).add(Duration(seconds: s)),
        ),
      );
      await tester.pump();
      clock.time = clock.time.add(const Duration(seconds: 1));
    }
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Rerouting…'), findsOneWidget);
    expect(find.text('You left the route'), findsOneWidget);

    hold.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('New route'), findsOneWidget);
    expect(find.text('Rerouting…'), findsNothing);

    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(find.textContaining('New route'), findsNothing);
  });

  testWidgets('guidance keeps going on the route overview', (tester) async {
    final fixes = StreamController<GeoPosition>.broadcast();
    addTearDown(fixes.close);
    await navigateFixture(tester, positions: _Stream(fixes.stream));

    await tester.tap(find.bySemanticsLabel('Route overview'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigateScreen), findsNothing);

    fixes.add(_fix(lat: 3.1122398, lng: 101.6656787));
    await tester.pumpAndSettle();
    final session = ProviderScope.containerOf(
      tester.element(find.byType(CtrlGoApp)),
    ).read(navigationSessionProvider)!;
    expect(session.guidance?.next.instruction, 'Turn right onto Jalan Bangsar');
  });

  testWidgets('one tap mutes voice guidance', (tester) async {
    await navigateFixture(tester);

    await tester.tap(find.bySemanticsLabel('Voice guidance on, mute'));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel('Voice guidance off, turn on'),
      findsOneWidget,
    );
  });

  test('roadOf takes the road out of an instruction', () {
    expect(roadOf('Turn left onto Jalan Ampang'), 'Jalan Ampang');
    expect(roadOf('Continue on Federal Hwy'), 'Federal Hwy');
    expect(roadOf('Make a U-turn'), 'Make a U-turn');
  });
}

/// A position source fed by hand.
class _Stream implements PositionSource {
  new(this.positions);

  @override
  final Stream<GeoPosition> positions;
}

class _StepClock implements Clock {
  DateTime time = DateTime(2026, 11, 30, 9, 41);

  @override
  DateTime now() => time;
}
