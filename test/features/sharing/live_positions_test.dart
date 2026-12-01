import 'dart:async';

import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/friends_screen.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
import '../../helpers/fake_live_positions.dart';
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
const _daniel = Profile(
  uid: 'daniel',
  displayName: 'Daniel Lim',
  username: 'dan',
);

final _now = DateTime(2026, 12, 1, 9, 41);

class _Fixed implements Clock {
  const new(this.time);
  final DateTime time;
  @override
  DateTime now() => time;
}

/// Fixes pushed by the test.
class _Feed implements PositionSource {
  final controller = StreamController<GeoPosition>.broadcast();
  @override
  Stream<GeoPosition> get positions => controller.stream;
}

Share _shareFrom(String owner, {ShareMode mode = ShareMode.live}) => Share(
  ownerId: owner,
  audienceIds: const ['aisyah'],
  mode: mode,
  startsAt: _now.subtract(const Duration(hours: 1)),
  expiresAt: _now.add(const Duration(hours: 2)),
);

LivePosition _at(String owner, Duration ago, {double lat = 3.13}) =>
    LivePosition(
      ownerId: owner,
      lat: lat,
      lng: 101.686,
      accuracyM: 10,
      updatedAt: _now.subtract(ago),
    );

Future<void> _pump(
  WidgetTester tester, {
  required FakeLivePositions live,
  FakeShares? shares,
  PositionSource? sharingPositions,
  Brightness brightness = Brightness.light,
}) async {
  await pumpApp(
    tester,
    brightness: brightness,
    clock: _Fixed(_now),
    // Aisyah is at Bangsar South.
    positions: SimulatedPositionSource.of([
      GeoPosition(lat: 3.111, lng: 101.666, timestamp: _now),
    ], clock: _Fixed(_now)),
    auth: FakeAuth(signedIn: const Account(uid: 'aisyah')),
    profiles: FakeProfiles([_aisyah]),
    friends: FakeFriends([_aisyah, _weijie, _priya, _daniel])
      ..friendships.addAll([
        pairId('aisyah', 'weijie'),
        pairId('aisyah', 'priya'),
        pairId('aisyah', 'daniel'),
      ]),
    shares: shares,
    sharingPositions: sharingPositions,
    livePositions: live,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Friends'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(FriendsScreen), findsOneWidget);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'friends sharing with you: live, stale, ETA only ($brightness)',
      (tester) async {
        await _pump(
          tester,
          brightness: brightness,
          live: FakeLivePositions(
            sharesWithMe: [
              _shareFrom('weijie'),
              _shareFrom('priya'),
              _shareFrom('daniel', mode: ShareMode.eta),
            ],
            at: [
              _at('weijie', const Duration(seconds: 20)),
              _at('priya', const Duration(minutes: 25)),
            ],
          ),
        );

        expect(find.text('SHARING WITH YOU · 3'), findsOneWidget);
        // Live: green dot, "now", how far.
        expect(
          find.bySemanticsLabel(
            RegExp(r'^Wei Jie Tan, sharing live, Updated now, \d'),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('live-dot')), findsOneWidget);

        // Stale: faded, grey dot, and its age in words.
        expect(find.text('Updated 25 min ago'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            RegExp('^Priya Nair, last seen, Updated 25 min'),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('stale-dot')), findsOneWidget);
        final faded = tester.widget<Opacity>(
          find.ancestor(of: find.text('P'), matching: find.byType(Opacity)),
        );
        expect(faded.opacity, lessThan(1));

        // ETA only: no position, no distance.
        expect(find.text('Sharing ETA only'), findsOneWidget);
      },
    );
  }

  testWidgets('a share that ended is not shown as sharing', (tester) async {
    await _pump(
      tester,
      live: FakeLivePositions(
        sharesWithMe: [_shareFrom('weijie').copyWith(expiresAt: _now)],
        at: [_at('weijie', const Duration(minutes: 1))],
      ),
    );
    expect(find.textContaining('SHARING WITH YOU'), findsNothing);
    expect(find.text('FRIENDS · 3'), findsOneWidget);
  });

  group('publishing', () {
    Share mine({ShareMode mode = ShareMode.live}) => Share(
      ownerId: 'aisyah',
      audienceIds: const ['weijie'],
      mode: mode,
      startsAt: _now,
      expiresAt: _now.add(const Duration(hours: 1)),
    );

    GeoPosition fix(int seconds, double lat) => GeoPosition(
      lat: lat,
      lng: 101.666,
      timestamp: _now.add(Duration(seconds: seconds)),
      accuracyM: 6,
    );

    testWidgets('while sharing live: throttled, from any screen', (
      tester,
    ) async {
      final feed = _Feed();
      final live = FakeLivePositions();
      await _pump(
        tester,
        live: live,
        shares: FakeShares([mine()]),
        sharingPositions: feed,
      );
      // Off the Friends tab: still publishing.
      await tester.tap(
        find.descendant(
          of: find.byType(CtNavBar),
          matching: find.bySemanticsLabel('Saved'),
        ),
      );
      await tester.pumpAndSettle();

      feed.controller
        ..add(fix(0, 3.111))
        ..add(fix(10, 3.112)) // too soon
        ..add(fix(40, 3.112)); // 30 s on and 110 m away
      await tester.pumpAndSettle();

      expect(live.published.map((p) => p.lat), [3.111, 3.112]);
      expect(live.published.first.ownerId, 'aisyah');
    });

    testWidgets('never while sharing ETA only', (tester) async {
      final feed = _Feed();
      final live = FakeLivePositions();
      await _pump(
        tester,
        live: live,
        shares: FakeShares([mine(mode: ShareMode.eta)]),
        sharingPositions: feed,
      );
      feed.controller.add(fix(0, 3.111));
      await tester.pumpAndSettle();
      expect(feed.controller.hasListener, isFalse);
      expect(live.published, isEmpty);
    });

    testWidgets('stops when the share stops', (tester) async {
      final feed = _Feed();
      final shares = FakeShares([mine()]);
      await _pump(
        tester,
        live: FakeLivePositions(),
        shares: shares,
        sharingPositions: feed,
      );
      expect(feed.controller.hasListener, isTrue);
      await shares.stop('aisyah');
      await tester.pumpAndSettle();
      expect(feed.controller.hasListener, isFalse);
    });
  });
}
