import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/search/domain/recent_search.dart';
import 'package:ctrlgo/features/settings/presentation/privacy_screen.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
import '../../helpers/fake_location_permission_repository.dart';
import '../../helpers/fake_recent_search_repository.dart';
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

final _nine = DateTime(2026, 12, 1, 9, 41);

class _Fixed implements Clock {
  const new(this.time);
  final DateTime time;
  @override
  DateTime now() => time;
}

Share _sharingWith(List<String> who) => Share(
  ownerId: 'aisyah',
  audienceIds: who,
  mode: ShareMode.live,
  startsAt: _nine,
  expiresAt: DateTime(2026, 12, 1, 18),
);

/// Aisyah with Wei Jie and Priya as friends, on Privacy via Profile.
Future<FakeLocationPermissionRepository> _privacy(
  WidgetTester tester, {
  required FakeShares shares,
  FakeRecentSearchRepository? recents,
  LocationAccess access = LocationAccess.whileUsing,
  Brightness brightness = Brightness.light,
}) async {
  final permissions = await pumpApp(
    tester,
    access: access,
    brightness: brightness,
    clock: _Fixed(_nine),
    recents: recents,
    auth: FakeAuth(signedIn: const Account(uid: 'aisyah')),
    profiles: FakeProfiles([_aisyah]),
    friends: FakeFriends([_aisyah, _weijie, _priya])
      ..friendships.addAll([
        pairId('aisyah', 'weijie'),
        pairId('aisyah', 'priya'),
      ]),
    shares: shares,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Profile'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Privacy & location'));
  await tester.pumpAndSettle();
  expect(find.byType(PrivacyScreen), findsOneWidget);
  return permissions;
}

bool _on(WidgetTester tester, String label) => tester
    .widget<CtToggle>(
      find.byWidgetPredicate((w) => w is CtToggle && w.label == label),
    )
    .value;

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('who sees you, permission, data ($brightness)', (tester) async {
      await _privacy(
        tester,
        brightness: brightness,
        shares: FakeShares([
          _sharingWith(['weijie']),
        ]),
      );
      expect(find.text('Sharing live with 1'), findsOneWidget);
      expect(_on(tester, 'Share with Wei Jie Tan'), isTrue);
      expect(_on(tester, 'Share with Priya Nair'), isFalse);
      await tester.scrollUntilVisible(find.text('Delete recent searches'), 200);
      expect(find.text('While using the app'), findsOneWidget);
      expect(
        find.textContaining('friends see where you last were'),
        findsOneWidget,
      );
      expect(_on(tester, 'Location history'), isFalse);
    });
  }

  testWidgets('Stop all removes the share, with Undo', (tester) async {
    final shares = FakeShares([
      _sharingWith(['weijie', 'priya']),
    ]);
    await _privacy(tester, shares: shares);

    await tester.tap(find.bySemanticsLabel('Stop sharing with everyone'));
    await tester.pumpAndSettle();

    expect(shares.byOwner, isEmpty);
    expect(find.text('No one can see you'), findsOneWidget);
    expect(_on(tester, 'Share with Wei Jie Tan'), isFalse);
    expect(find.text('Location sharing stopped'), findsOneWidget);
  });

  testWidgets('per person: add, remove; the last one off stops it', (
    tester,
  ) async {
    final shares = FakeShares([
      _sharingWith(['weijie']),
    ]);
    await _privacy(tester, shares: shares);

    await tester.tap(find.bySemanticsLabel('Share with Priya Nair'));
    await tester.pumpAndSettle();
    expect(shares.byOwner['aisyah']!.audienceIds, ['weijie', 'priya']);
    expect(find.text('Sharing live with 2'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Share with Wei Jie Tan'));
    await tester.pumpAndSettle();
    expect(shares.byOwner['aisyah']!.audienceIds, ['priya']);

    await tester.tap(find.bySemanticsLabel('Share with Priya Nair'));
    await tester.pumpAndSettle();
    expect(shares.byOwner, isEmpty);
    expect(find.text('No one can see you'), findsOneWidget);
  });

  testWidgets('switching someone on while not sharing opens the sheet', (
    tester,
  ) async {
    await _privacy(tester, shares: FakeShares());
    await tester.tap(find.bySemanticsLabel('Share with Priya Nair'));
    await tester.pumpAndSettle();
    expect(find.byType(ShareSheet), findsOneWidget);
  });

  testWidgets('another permission level goes to Settings', (tester) async {
    final permissions = await _privacy(tester, shares: FakeShares());
    await tester.ensureVisible(find.text('Always'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Always'));
    await tester.pumpAndSettle();
    expect(permissions.settingsOpened, 1);
  });

  testWidgets('delete recent searches, after confirming', (tester) async {
    final recents = FakeRecentSearchRepository([
      const RecentSearch.query(query: 'klcc'),
    ]);
    await _privacy(tester, shares: FakeShares(), recents: recents);
    await tester.ensureVisible(find.text('Delete recent searches'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete recent searches'));
    await tester.pumpAndSettle();
    expect(find.text('Delete recent searches?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(recents.items, isEmpty);
    expect(find.text('Recent searches deleted'), findsOneWidget);
  });
}
