import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/map/presentation/explore_screen.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/routes/presentation/route_prefs_screen.dart';
import 'package:ctrlgo/features/routes/presentation/route_widgets.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_routes.dart';
import '../../helpers/pump_app.dart';

const _suria = RouteDestination('Suria KLCC', WaypointPlace('suria'));

final _here = SimulatedPositionSource.of([
  GeoPosition(lat: 3.1105, lng: 101.666, timestamp: DateTime.utc(2026)),
], clock: const SystemClock());

Future<FixtureRoutesRepository> _openRoutes(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
}) async {
  final repo = FixtureRoutesRepository();
  await pumpApp(tester, routes: repo, positions: _here, brightness: brightness);
  unawaited(
    GoRouter.of(tester.element(find.byType(ExploreScreen)))
        .push(_suria.location),
  );
  await tester.pumpAndSettle();
  expect(find.byType(RoutesScreen), findsOneWidget);
  return repo;
}

Future<void> _options(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Route options'));
  await tester.pumpAndSettle();
  expect(find.byType(RoutePrefsScreen), findsOneWidget);
}

void main() {
  testWidgets('Motorcycle fetches two-wheeler routes', (tester) async {
    final repo = await _openRoutes(tester);
    await tester.tap(find.bySemanticsLabel('Motorcycle'));
    await tester.pumpAndSettle();

    expect(repo.calls.last.mode, TravelMode.motorcycle);
    expect(find.byType(RouteOptionCard), findsNWidgets(3));
    // Google flags no tolls for bikes here.
    expect(find.text('Tolls'), findsNothing);
  });

  testWidgets('Avoid tolls refetches, and the cards still say Tolls', (
    tester,
  ) async {
    final repo = await _openRoutes(tester);
    expect(repo.calls.last.prefs.avoidTolls, isFalse);

    await _options(tester);
    await tester.tap(find.bySemanticsLabel('Avoid tolls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(repo.calls.last.prefs, const RoutePrefs(avoidTolls: true));
    // The recorded answer: other routes, still tolled. Honest tag, no RM.
    expect(find.text('Tolls'), findsNWidgets(3));
    expect(find.textContaining('RM'), findsNothing);
  });

  testWidgets('choices are kept on the device', (tester) async {
    await _openRoutes(tester);
    await _options(tester);
    await tester.tap(find.bySemanticsLabel('Avoid highways'));
    await tester.tap(find.text('Motorcycle'));
    await tester.pumpAndSettle();

    final prefs = ProviderScope.containerOf(
      tester.element(find.byType(RoutePrefsScreen)),
    ).read(sharedPreferencesProvider);
    expect(prefs.getBool('avoidHighways'), isTrue);
    expect(prefs.getString('defaultVehicle'), 'motorcycle');
    expect(find.textContaining('two-wheeler routing'), findsOneWidget);
  });

  testWidgets('walking ignores the avoid switches', (tester) async {
    final repo = await _openRoutes(tester);
    await _options(tester);
    await tester.tap(find.bySemanticsLabel('Avoid tolls'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Walk'));
    await tester.pumpAndSettle();
    expect(repo.calls.last.mode, TravelMode.walk);
    expect(repo.calls.last.prefs, const RoutePrefs());
  });

  for (final brightness in Brightness.values) {
    testWidgets('Route options ($brightness)', (tester) async {
      await _openRoutes(tester, brightness: brightness);
      await _options(tester);
      expect(find.text('VEHICLE'), findsOneWidget);
      expect(find.text('AVOID'), findsOneWidget);
      // The hand-written car fixture has no toll warnings.
      expect(
        find.text('Google shows no toll roads on this route'),
        findsOneWidget,
      );
      expect(find.textContaining('doesn’t give toll prices'), findsOneWidget);
    });
  }
}
