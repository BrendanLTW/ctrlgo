import 'dart:async';

import 'package:ctrlgo/app/router.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_fab.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
import '../../helpers/fake_shares.dart';
import '../../helpers/pump_app.dart';

/// intl puts a narrow no-break space before AM and PM.
String _t(String s) =>
    s.replaceAll(' AM', '\u202fAM').replaceAll(' PM', '\u202fPM');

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

class _At implements Clock {
  new(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

/// Aisyah at 9:41 AM with two friends, Share sheet open from the Friends FAB.
Future<FakeShares> _open(
  WidgetTester tester, {
  PositionSource? positions,
  FakeShares? shares,
  Clock? clock,
  Brightness brightness = Brightness.light,
  bool withFriends = true,
}) async {
  final fake = shares ?? FakeShares();
  final friends = FakeFriends([_aisyah, _weijie, _priya]);
  if (withFriends) {
    friends.friendships
      ..add(pairId('aisyah', 'weijie'))
      ..add(pairId('aisyah', 'priya'));
  }
  await pumpApp(
    tester,
    brightness: brightness,
    clock: clock ?? _At(DateTime(2026, 12, 1, 9, 41)),
    auth: FakeAuth(signedIn: const Account(uid: 'aisyah')),
    profiles: FakeProfiles([_aisyah]),
    friends: friends,
    shares: fake,
    positions: positions,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Friends'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byType(CtFab));
  await tester.pumpAndSettle();
  expect(find.byType(ShareSheet), findsOneWidget);
  return fake;
}

Finder _inSheet(String text) =>
    find.descendant(of: find.byType(ShareSheet), matching: find.text(text));

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('choosing: durations end where they say ($brightness)', (
      tester,
    ) async {
      await _open(tester, brightness: brightness);
      expect(find.text('Share my location'), findsOneWidget);
      expect(find.text(_t('til 9:56 AM')), findsOneWidget);
      expect(find.text(_t('til 10:41 AM')), findsOneWidget);
      expect(find.text(_t('til 6:00 PM')), findsOneWidget);
      expect(find.text('24 h, renewable'), findsOneWidget);
      expect(
        find.textContaining(_t('stops by itself at 10:41 AM')),
        findsOneWidget,
      );
      // Nobody is picked for you.
      expect(find.text('0 selected'), findsOneWidget);
      expect(find.text('Pick at least one person'), findsOneWidget);
    });
  }

  testWidgets('share live with two for 15 minutes', (tester) async {
    final shares = await _open(tester);
    await tester.tap(find.text('15 min'));
    await tester.tap(_inSheet('Wei Jie Tan'));
    await tester.tap(_inSheet('Priya Nair'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Share with 2 people'));
    await tester.pumpAndSettle();

    final share = shares.byOwner['aisyah']!;
    expect(share.audienceIds, unorderedEquals(['weijie', 'priya']));
    expect(share.mode, ShareMode.live);
    expect(share.expiresAt, DateTime(2026, 12, 1, 9, 56));
    expect(find.text('You’re sharing your location'), findsOneWidget);
    expect(
      find.text(
        _t(
          'Live location is visible to Wei Jie Tan and Priya Nair '
          'until 9:56 AM.',
        ),
      ),
      findsOneWidget,
    );
    // Only "Always" offers to keep going.
    expect(find.text('Keep sharing 24 more hours'), findsNothing);
  });

  testWidgets('ETA only', (tester) async {
    final shares = await _open(tester);
    await tester.tap(find.text('ETA only'));
    await tester.tap(_inSheet('Wei Jie Tan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share with 1 person'));
    await tester.pumpAndSettle();
    expect(shares.byOwner['aisyah']!.mode, ShareMode.eta);
    expect(
      find.textContaining('Your ETA is visible to Wei Jie Tan'),
      findsOneWidget,
    );
  });

  testWidgets('Always is 24 hours and can be kept going', (tester) async {
    final clock = _At(DateTime(2026, 12, 1, 9, 41));
    final shares = await _open(tester, clock: clock);
    await tester.tap(find.text('Always'));
    await tester.tap(_inSheet('Wei Jie Tan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('stops after 24 hours'), findsOneWidget);
    await tester.tap(find.text('Share with 1 person'));
    await tester.pumpAndSettle();
    expect(shares.byOwner['aisyah']!.expiresAt, DateTime(2026, 12, 2, 9, 41));

    clock.time = DateTime(2026, 12, 2, 8);
    await tester.tap(find.text('Keep sharing 24 more hours'));
    await tester.pumpAndSettle();
    expect(shares.byOwner['aisyah']!.expiresAt, DateTime(2026, 12, 3, 8));
  });

  testWidgets('stop sharing from the sheet', (tester) async {
    final shares = FakeShares([
      Share(
        ownerId: 'aisyah',
        audienceIds: const ['weijie'],
        mode: ShareMode.live,
        startsAt: DateTime(2026, 12, 1, 9),
        expiresAt: DateTime(2026, 12, 1, 18),
      ),
    ]);
    await _open(tester, shares: shares);
    expect(find.text('You’re sharing your location'), findsOneWidget);
    await tester.tap(find.text('Stop sharing now'));
    await tester.pumpAndSettle();
    expect(shares.byOwner, isEmpty);
    expect(find.byType(ShareSheet), findsNothing);
  });

  testWidgets('an ended share is treated as not sharing', (tester) async {
    final shares = FakeShares([
      Share(
        ownerId: 'aisyah',
        audienceIds: const ['weijie'],
        mode: ShareMode.live,
        startsAt: DateTime(2026, 12, 1, 9),
        expiresAt: DateTime(2026, 12, 1, 9, 15),
      ),
    ]);
    await _open(tester, shares: shares);
    expect(find.text('You’re sharing your location'), findsNothing);
    expect(find.text('Share my location'), findsOneWidget);
  });

  testWidgets('no friends yet: add one first', (tester) async {
    await _open(tester, withFriends: false);
    expect(find.textContaining('Add a friend first'), findsOneWidget);
    expect(find.text('Pick at least one person'), findsOneWidget);
  });

  testWidgets('Routes: Share ETA shares until you arrive', (tester) async {
    // Routes needs a start: Bangsar South.
    final shares = await _open(
      tester,
      positions: SimulatedPositionSource.of([
        GeoPosition(lat: 3.1105, lng: 101.666, timestamp: DateTime.utc(2026)),
      ], clock: const SystemClock()),
    );
    // Close the Friends sheet and go to routes for Suria KLCC.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    unawaited(
      ProviderScope.containerOf(tester.element(find.byType(CtNavBar)))
          .read(appRouterProvider)
          .push(
            const RouteDestination(
              'Suria KLCC',
              Waypoint.place('fixture-suria-klcc'),
            ).location,
          ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RoutesScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Share ETA with friends'));
    await tester.pumpAndSettle();
    expect(find.text('Share my ETA'), findsOneWidget);
    expect(find.text('Until you arrive'), findsOneWidget);
    expect(
      find.text('Stops by itself when you arrive at Suria KLCC.'),
      findsOneWidget,
    );
    await tester.tap(_inSheet('Wei Jie Tan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share with 1 person'));
    await tester.pumpAndSettle();

    final share = shares.byOwner['aisyah']!;
    expect(share.mode, ShareMode.eta);
    expect(share.endsOnArrival, isTrue);
    expect(share.destination, 'Suria KLCC');
    // The recommended route's time from the 9:41 clock.
    expect(share.eta!.isAfter(DateTime(2026, 12, 1, 9, 41)), isTrue);
    expect(share.expiresAt, share.eta!.add(const Duration(hours: 1)));
    expect(
      find.text('Your ETA is visible to Wei Jie Tan until you arrive.'),
      findsOneWidget,
    );
  });
}
