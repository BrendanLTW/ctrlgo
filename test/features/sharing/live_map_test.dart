import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/live_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
import '../../helpers/fake_live_positions.dart';
import '../../helpers/fake_saved_places.dart';
import '../../helpers/fake_shares.dart';
import '../../helpers/pump_app.dart';

const _aisyah = Profile(
  uid: 'aisyah',
  displayName: 'Aisyah Rahman',
  username: 'aisyah.r',
);
const _weijie = Profile(
  uid: 'weijie',
  displayName: 'Wei Jie Tan',
  username: 'weijie.t',
);
const _priya = Profile(
  uid: 'priya',
  displayName: 'Priya Nair',
  username: 'priya',
);

final _now = DateTime(2026, 12, 1, 9, 41);

class _Fixed implements Clock {
  const new(this.time);
  final DateTime time;
  @override
  DateTime now() => time;
}

Share _live(String owner) => Share(
  ownerId: owner,
  audienceIds: const ['aisyah'],
  mode: ShareMode.live,
  startsAt: _now.subtract(const Duration(hours: 1)),
  expiresAt: _now.add(const Duration(hours: 2)),
);

/// Aisyah at Bangsar South; Wei Jie moving near Mid Valley at 34 km/h with
/// 31% battery; Priya at Pavilion, last seen 12 min ago.
Future<FakeTravelTimes> _openMap(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
  FakeShares? shares,
}) async {
  final travel = FakeTravelTimes()..time = const Duration(minutes: 7);
  await pumpApp(
    tester,
    brightness: brightness,
    clock: _Fixed(_now),
    travel: travel,
    positions: SimulatedPositionSource.of([
      GeoPosition(lat: 3.111, lng: 101.666, timestamp: _now),
    ], clock: _Fixed(_now)),
    auth: FakeAuth(signedIn: const Account(uid: 'aisyah')),
    profiles: FakeProfiles([_aisyah]),
    friends: FakeFriends([_aisyah, _weijie, _priya])
      ..friendships.addAll([
        pairId('aisyah', 'weijie'),
        pairId('aisyah', 'priya'),
      ]),
    shares: shares,
    livePositions: FakeLivePositions(
      sharesWithMe: [_live('weijie'), _live('priya')],
      at: [
        LivePosition(
          ownerId: 'weijie',
          lat: 3.118,
          lng: 101.677,
          accuracyM: 8,
          speedKmh: 34,
          battery: 31,
          updatedAt: _now.subtract(const Duration(seconds: 20)),
        ),
        LivePosition(
          ownerId: 'priya',
          lat: 3.149,
          lng: 101.713,
          accuracyM: 12,
          battery: 82,
          updatedAt: _now.subtract(const Duration(minutes: 12)),
        ),
      ],
    ),
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Friends'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Friends on the map'));
  await tester.pumpAndSettle();
  expect(find.byType(LiveMapScreen), findsOneWidget);
  return travel;
}

Marker _marker(WidgetTester tester, String id) => tester
    .widget<GoogleMap>(find.byType(GoogleMap))
    .markers
    .firstWhere((m) => m.markerId.value == id);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('pins for everyone sharing live, sheet for one ($brightness)', (
      tester,
    ) async {
      await _openMap(tester, brightness: brightness);
      expect(find.text('2 friends sharing live'), findsOneWidget);
      expect(_marker(tester, 'friend-weijie'), isNotNull);
      expect(_marker(tester, 'friend-priya'), isNotNull);
      expect(_marker(tester, 'me'), isNotNull);

      // Names sort first: Priya is selected to start.
      expect(find.text('Priya Nair'), findsOneWidget);
    });
  }

  testWidgets('selecting a pin updates the sheet', (tester) async {
    await _openMap(tester);
    // Priya: stale, still, her age and battery.
    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.text('Still'), findsOneWidget);
    expect(find.text('Updated 12 min ago'), findsOneWidget);
    expect(find.bySemanticsLabel('Battery 82%'), findsOneWidget);

    _marker(tester, 'friend-weijie').onTap!();
    await tester.pumpAndSettle();

    expect(find.text('Wei Jie Tan'), findsOneWidget);
    expect(find.text('Priya Nair'), findsNothing);
    expect(find.text('Moving · 34 km/h'), findsOneWidget);
    expect(find.text('Updated now'), findsOneWidget);
    expect(find.text('7 min drive'), findsOneWidget);
    expect(find.bySemanticsLabel('Battery 31%'), findsOneWidget);
    expect(find.text('1.4 km'), findsOneWidget);
  });

  testWidgets('Notify me is remembered per friend', (tester) async {
    await _openMap(tester);
    await tester.tap(find.text('Notify me'));
    await tester.pumpAndSettle();
    expect(find.text('Notifying'), findsOneWidget);

    _marker(tester, 'friend-weijie').onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Notify me'), findsOneWidget);
  });

  testWidgets('Directions routes to where they are', (tester) async {
    await _openMap(tester);
    await tester.tap(find.text('Directions'));
    await tester.pumpAndSettle();
    expect(find.byType(RoutesScreen), findsOneWidget);
  });

  testWidgets('your own share shows its time left', (tester) async {
    await _openMap(
      tester,
      shares: FakeShares([
        Share(
          ownerId: 'aisyah',
          audienceIds: const ['weijie'],
          mode: ShareMode.live,
          startsAt: _now,
          expiresAt: _now.add(const Duration(hours: 8, minutes: 19)),
        ),
      ]),
    );
    expect(find.text('You’re sharing · 8 h 19 min left'), findsOneWidget);
  });
}
