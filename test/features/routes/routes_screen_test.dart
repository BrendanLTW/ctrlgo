import 'dart:async';

import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/core/widgets/skeleton.dart';
import 'package:ctrlgo/features/map/presentation/explore_screen.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/routes/presentation/route_widgets.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../helpers/fake_routes.dart';
import '../../helpers/pump_app.dart';

const _suria = RouteDestination('Suria KLCC', WaypointPlace('suria'));

final _here = SimulatedPositionSource.of([
  GeoPosition(lat: 3.1105, lng: 101.666, timestamp: DateTime.utc(2026)),
], clock: const SystemClock());

/// Opens Routes to Suria KLCC from Explore, as a search pick would.
Future<FixtureRoutesRepository> _openRoutes(
  WidgetTester tester, {
  FixtureRoutesRepository? routes,
  Brightness brightness = Brightness.light,
  bool settle = true,
}) async {
  final repo = routes ?? FixtureRoutesRepository();
  await pumpApp(tester, routes: repo, positions: _here, brightness: brightness);
  unawaited(
    GoRouter.of(tester.element(find.byType(ExploreScreen)))
        .push(_suria.location),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  expect(find.byType(RoutesScreen), findsOneWidget);
  return repo;
}

List<bool> _selectedCards(WidgetTester tester) => [
  for (final card in tester.widgetList<RouteOptionCard>(
    find.byType(RouteOptionCard),
  ))
    card.selected,
];

GoogleMap _map(WidgetTester tester) =>
    tester.widget<GoogleMap>(find.byType(GoogleMap));

Polyline _selectedLine(WidgetTester tester) =>
    _map(tester).polylines
        .firstWhere((p) => p.polylineId == const PolylineId('sel'));

void main() {
  testWidgets('shows three routes, the first selected', (tester) async {
    await _openRoutes(tester);

    expect(find.byType(RouteOptionCard), findsNWidgets(3));
    expect(_selectedCards(tester), [true, false, false]);
    expect(find.text('Suria KLCC'), findsOneWidget);
    expect(find.text('Your location'), findsOneWidget);
    expect(find.text('Fastest'), findsOneWidget);
    expect(find.text('+4 min'), findsOneWidget);
    expect(find.text('Start · 18 min'), findsOneWidget);
  });

  group('selecting a route', () {
    testWidgets('tapping a card selects it', (tester) async {
      await _openRoutes(tester);
      final second = tester
          .widgetList<RouteOptionCard>(find.byType(RouteOptionCard))
          .elementAt(1)
          .route;

      await tester.tap(find.byType(RouteOptionCard).at(1));
      await tester.pumpAndSettle();

      expect(_selectedCards(tester), [false, true, false]);
      expect(find.text('Start · 22 min'), findsOneWidget);
      expect(
        _selectedLine(tester).points.first,
        LatLng(second.points.first.lat, second.points.first.lng),
        reason: 'the selected route is the one drawn in go',
      );
    });

    testWidgets('tapping an ETA bubble selects its route', (tester) async {
      await _openRoutes(tester);

      final bubble = _map(tester).markers
          .firstWhere((m) => m.markerId == const MarkerId('eta-2'));
      bubble.onTap!();
      await tester.pumpAndSettle();

      expect(_selectedCards(tester), [false, false, true]);
      expect(find.text('Start · 25 min'), findsOneWidget);
    });

    testWidgets('the selected route is drawn on top', (tester) async {
      await _openRoutes(tester);

      final lines = _map(tester).polylines;
      final top = lines.reduce((a, b) => a.zIndex >= b.zIndex ? a : b);
      expect(top.polylineId.value, startsWith('traffic'));
      final sel = _selectedLine(tester);
      for (final alt in lines.where(
        (l) => l.polylineId.value.startsWith('alt'),
      )) {
        expect(sel.zIndex, greaterThan(alt.zIndex));
      }
      expect(
        lines.where((l) => l.polylineId.value.startsWith('traffic')),
        isNotEmpty,
        reason: 'the moderate stretch is drawn over the route',
      );
    });
  });

  group('RoutesLoading', () {
    testWidgets('skeletons and a disabled Start while fetching', (
      tester,
    ) async {
      final hold = Completer<void>();
      final repo = FixtureRoutesRepository()..hold = hold;
      await _openRoutes(tester, routes: repo, settle: false);

      expect(find.text('Finding the best routes…'), findsOneWidget);
      expect(find.byType(Skeleton), findsNWidgets(6));
      final start = tester.widget<FilledButton>(
        find.descendant(
          of: find.byType(CtButton),
          matching: find.byType(FilledButton),
        ),
      );
      expect(start.onPressed, isNull);

      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RouteOptionCard), findsNWidgets(3));
      expect(find.byType(Skeleton), findsNothing);
    });
  });

  group('NoRoute', () {
    testWidgets('a failure explains and offers Try again', (tester) async {
      final repo = FixtureRoutesRepository()..failWith = Exception('offline');
      await _openRoutes(tester, routes: repo);

      expect(find.text('Can’t load routes to Suria KLCC'), findsOneWidget);
      expect(find.textContaining('saved places'), findsOneWidget);

      repo.failWith = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(repo.calls, hasLength(2));
      expect(find.byType(RouteOptionCard), findsNWidgets(3));
    });

    testWidgets('no route at all says so, without Try again', (tester) async {
      final repo = FixtureRoutesRepository()..empty = true;
      await _openRoutes(tester, routes: repo);

      expect(find.text('No routes to Suria KLCC'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  testWidgets('switching to Walk fetches walking routes', (tester) async {
    final repo = await _openRoutes(tester);

    await tester.tap(find.bySemanticsLabel('Walk'));
    await tester.pumpAndSettle();

    expect(repo.calls.last.mode, TravelMode.walk);
    expect(find.byType(RouteOptionCard), findsOneWidget);
    expect(find.text('Start · 1 h 12 min'), findsOneWidget);
  });

  testWidgets('swap routes from the destination back to you', (tester) async {
    final repo = await _openRoutes(tester);
    expect(repo.calls.single.to, _suria.waypoint);

    await tester.tap(find.bySemanticsLabel('Swap start and destination'));
    await tester.pumpAndSettle();

    expect(repo.calls.last.from, _suria.waypoint);
    expect(repo.calls.last.to, const Waypoint.at(3.1105, 101.666));
  });

  testWidgets('Back returns to where you came from', (tester) async {
    await _openRoutes(tester);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(RoutesScreen), findsNothing);
  });

  test('a destination round-trips through the URL', () {
    for (final d in const [
      _suria,
      RouteDestination('Mum’s house', WaypointAt(3.142, 101.63)),
    ]) {
      final uri = Uri.parse(d.location);
      expect(RouteDestination.fromQuery(uri.queryParameters), d);
    }
    expect(RouteDestination.fromQuery(const {'name': 'x'}), isNull);
  });

  testWidgets('renders in dark mode', (tester) async {
    await _openRoutes(tester, brightness: Brightness.dark);

    expect(tester.takeException(), isNull);
    expect(find.byType(RouteOptionCard), findsNWidgets(3));
  });
}
