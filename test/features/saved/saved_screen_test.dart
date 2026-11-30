import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_chip.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/core/widgets/ct_toast.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/saved/presentation/place_edit_screen.dart';
import 'package:ctrlgo/features/saved/presentation/saved_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_saved_places.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

const _home = SavedPlace(
  id: 1,
  name: 'Home',
  lat: 3.142,
  lng: 101.630,
  kind: PlaceKind.home,
  address: 'Jalan Tun Mohd Fuad, TTDI',
);
const _work = SavedPlace(
  id: 2,
  name: 'Work',
  lat: 3.157,
  lng: 101.713,
  kind: PlaceKind.work,
  address: 'Menara Maxis, KLCC',
);
const _suria = SavedPlace(
  id: 7,
  name: 'Suria KLCC',
  lat: 3.158,
  lng: 101.712,
  address: 'Jalan Ampang',
);

/// One fix at Bangsar South, so drive times can be worked out.
final _here = SimulatedPositionSource.of([
  GeoPosition(lat: 3.111, lng: 101.666, timestamp: DateTime.utc(2026)),
], clock: const SystemClock());

Future<FakeSavedPlaceRepository> _pumpSaved(
  WidgetTester tester, {
  List<SavedPlace> places = const [_home, _work, _suria],
  FakeTravelTimes? travel,
  Brightness brightness = Brightness.light,
}) async {
  final saved = FakeSavedPlaceRepository(places);
  await pumpApp(
    tester,
    saved: saved,
    travel: travel,
    positions: _here,
    brightness: brightness,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Saved'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(SavedScreen), findsOneWidget);
  return saved;
}

void _resume(WidgetTester tester) {
  [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);
}

void main() {
  testWidgets('Home and Work show their area and drive time', (tester) async {
    await _pumpSaved(
      tester,
      travel: FakeTravelTimes()..time = const Duration(minutes: 12),
    );

    expect(find.text('Jalan Tun Mohd Fuad, TTDI'), findsOneWidget);
    expect(find.text('Menara Maxis, KLCC'), findsOneWidget);
    expect(find.text('12 min'), findsNWidgets(2));
    expect(find.text('FAVOURITES · 1'), findsOneWidget);
    expect(find.text('Suria KLCC'), findsOneWidget);
  });

  testWidgets('travel time refreshes when the app resumes', (tester) async {
    final travel = FakeTravelTimes()..time = const Duration(minutes: 12);
    await _pumpSaved(tester, travel: travel);
    expect(find.text('12 min'), findsNWidgets(2));
    final asked = travel.asked;

    travel.time = const Duration(minutes: 25); // traffic got worse
    _resume(tester);
    await tester.pumpAndSettle();

    expect(travel.asked, asked + 2, reason: 'Home and Work asked again');
    expect(find.text('25 min'), findsNWidgets(2));
    expect(find.text('12 min'), findsNothing);
  });

  testWidgets('no drive time until one is known', (tester) async {
    await _pumpSaved(tester);

    expect(find.textContaining('min'), findsNothing);
  });

  group('delete with Undo', () {
    testWidgets('Edit, remove, Undo brings back the same place', (
      tester,
    ) async {
      final saved = await _pumpSaved(tester);

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Remove Suria KLCC'));
      await tester.pumpAndSettle();

      expect(saved.byId.containsKey(7), isFalse);
      expect(find.text('Suria KLCC'), findsNothing);
      expect(find.text('Removed “Suria KLCC”'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(saved.byId[7], _suria, reason: 'same id, same fields');
      expect(find.text('Suria KLCC'), findsOneWidget);
      expect(find.byType(CtToast), findsNothing);
    });

    testWidgets('the toast goes after 3.5 s', (tester) async {
      await _pumpSaved(tester);
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Remove Suria KLCC'));
      // Single frames: settling would also play out the ripple's time.
      await tester.pump();
      await tester.pump();
      expect(find.byType(CtToast), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 3400));
      expect(find.byType(CtToast), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CtToast), findsNothing);
    });

    testWidgets('Delete place in PlaceEdit also offers Undo', (tester) async {
      final saved = await _pumpSaved(tester);

      await tester.tap(find.byTooltip('Edit Suria KLCC'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete place'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceEditScreen), findsNothing);
      expect(saved.byId.containsKey(7), isFalse);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved.byId[7], _suria);
    });
  });

  group('PlaceEdit', () {
    testWidgets('an empty Home card adds a Home', (tester) async {
      final saved = await _pumpSaved(tester, places: const [_suria]);

      expect(find.text('Add your home'), findsOneWidget);
      await tester.tap(find.text('Add your home'));
      await tester.pumpAndSettle();

      expect(find.text('New place'), findsOneWidget);
      expect(
        tester.widget<CtChip>(find.widgetWithText(CtChip, 'Home')).selected,
        isTrue,
      );

      await tester.enterText(find.byType(TextField), 'TTDI flat');
      await tester.pump(); // Save turns on once there's a name
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final added = saved.byId.values.firstWhere((p) => p.name == 'TTDI flat');
      expect(added.kind, PlaceKind.home);
      expect(find.byType(SavedScreen), findsOneWidget);
    });

    testWidgets('Save stays off while the name is blank', (tester) async {
      await _pumpSaved(tester);
      await tester.tap(find.bySemanticsLabel('Add a saved place'));
      await tester.pumpAndSettle();

      final save = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Save'),
      );
      expect(save.onPressed, isNull);
    });

    testWidgets('making a favourite the Home warns, then moves the old one', (
      tester,
    ) async {
      final saved = await _pumpSaved(tester);
      await tester.tap(find.byTooltip('Edit Suria KLCC'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(
        find.text('Replaces “Home”, which moves to your favourites.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(saved.byId[7]!.kind, PlaceKind.home);
      expect(saved.byId[1]!.kind, PlaceKind.favourite);
    });

    testWidgets('picks an icon colour', (tester) async {
      final saved = await _pumpSaved(tester);
      await tester.tap(find.byTooltip('Edit Suria KLCC'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Blue'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(saved.byId[7]!.tone, PlaceTone.blue);
    });

    testWidgets('Drop a pin from SearchEmpty opens a new place', (
      tester,
    ) async {
      const query = 'Kedai Kopi Lai Foong';
      await pumpApp(
        tester,
        places: FixturePlaceSearchRepository()..noMatches.add(query),
      );
      await tester.tap(find.text('Where to?'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), query);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Drop a pin instead'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceEditScreen), findsOneWidget);
      expect(find.text('New place'), findsOneWidget);
    });

    testWidgets('the Saved FAB opens a new place', (tester) async {
      await _pumpSaved(tester);

      await tester.tap(find.bySemanticsLabel('Add a saved place'));
      await tester.pumpAndSettle();

      expect(find.text('New place'), findsOneWidget);
    });
  });

  testWidgets('renders in dark mode', (tester) async {
    await _pumpSaved(
      tester,
      brightness: Brightness.dark,
      travel: FakeTravelTimes()..time = const Duration(minutes: 12),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Suria KLCC'), findsOneWidget);
  });
}
