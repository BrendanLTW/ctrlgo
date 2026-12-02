import 'dart:convert';

import 'package:ctrlgo/app/app.dart';
import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_widgets.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/search/data/google_places_repository.dart';
import 'package:ctrlgo/features/search/domain/place_search_repository.dart';
import 'package:ctrlgo/features/search/domain/place_suggestion.dart';
import 'package:ctrlgo/features/search/domain/recent_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.g.dart';

/// Search "klcc" → pick Suria KLCC → routes → select the second (PLAN 1.8).
/// The real app on a device, with recorded fixtures instead of Google's
/// APIs and a fixed position at Bangsar South.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('search, pick, compare routes, pick the second', (tester) async {
    // main.dart provides this; route preferences read it.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationPermissionRepositoryProvider.overrideWithValue(_Granted()),
          positionSourceProvider.overrideWithValue(
            SimulatedPositionSource.of([
              GeoPosition(
                lat: 3.1105,
                lng: 101.666,
                timestamp: DateTime.utc(2026),
              ),
            ], clock: const SystemClock()),
          ),
          placeSearchRepositoryProvider.overrideWithValue(_Places()),
          routesRepositoryProvider.overrideWithValue(_Routes()),
          recentSearchRepositoryProvider.overrideWithValue(_Recents()),
          savedPlaceRepositoryProvider.overrideWithValue(_Saved()),
        ],
        child: const CtrlGoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Where to?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'klcc');
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('SUGGESTIONS'), findsOneWidget);

    await tester.tap(find.textContaining('Suria', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.byType(RoutesScreen), findsOneWidget);
    expect(find.byType(RouteOptionCard), findsNWidgets(3));
    expect(find.text('Start · 18 min'), findsOneWidget);

    await tester.tap(find.byType(RouteOptionCard).at(1));
    await tester.pumpAndSettle();

    final cards = tester.widgetList<RouteOptionCard>(
      find.byType(RouteOptionCard),
    );
    expect([for (final c in cards) c.selected], [false, true, false]);
    expect(find.text('Start · 22 min'), findsOneWidget);
  });
}

class _Granted implements LocationPermissionRepository {
  @override
  Future<LocationAccess> check() async => LocationAccess.whileUsing;
  @override
  Future<LocationAccess> request() async => LocationAccess.whileUsing;
  @override
  Future<bool> openSettings() async => true;
}

class _Places implements PlaceSearchRepository {
  @override
  Future<List<PlaceSuggestion>> autocomplete(
    String input, {
    required String sessionToken,
    GeoPosition? near,
  }) async =>
      parseAutocomplete(jsonDecode(autocompleteKlcc) as Map<String, dynamic>);
}

class _Routes implements RoutesRepository {
  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
    RoutePrefs prefs = const RoutePrefs(),
  }) async => parseRoutes(
    jsonDecode(mode == TravelMode.car ? carRoutes : walkRoutes)
        as Map<String, dynamic>,
  );
}

class _Recents implements RecentSearchRepository {
  @override
  Stream<List<RecentSearch>> watchRecent() => Stream.value(const []);
  @override
  Future<void> add(RecentSearch search) async {}
  @override
  Future<void> clear() async {}
}

class _Saved implements SavedPlaceRepository {
  @override
  Stream<List<SavedPlace>> watchAll() => Stream.value(const []);
  @override
  Future<SavedPlace?> get(int id) async => null;
  @override
  Future<int> save(SavedPlace place) async => 1;
  @override
  Future<SavedPlace?> delete(int id) async => null;
  @override
  Future<void> restore(SavedPlace place) async {}
}
