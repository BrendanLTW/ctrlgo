import 'package:ctrlgo/core/theme/ct_theme.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_fab.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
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

class _At implements Clock {
  new(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

final _nine = DateTime(2026, 12, 1, 9, 41);

Share _sharing({Duration left = const Duration(hours: 8)}) => Share(
  ownerId: 'aisyah',
  audienceIds: const ['weijie'],
  mode: ShareMode.live,
  startsAt: _nine,
  expiresAt: _nine.add(left),
);

Future<void> _friends(
  WidgetTester tester, {
  required FakeShares shares,
  Clock? clock,
  Brightness brightness = Brightness.light,
}) async {
  await pumpApp(
    tester,
    brightness: brightness,
    clock: clock ?? _At(_nine),
    auth: FakeAuth(signedIn: const Account(uid: 'aisyah')),
    profiles: FakeProfiles([_aisyah]),
    friends: FakeFriends([_aisyah, _weijie])
      ..friendships.add(pairId('aisyah', 'weijie')),
    shares: shares,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Friends'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('banner while sharing, and while not ($brightness)', (
      tester,
    ) async {
      final shares = FakeShares([_sharing()]);
      await _friends(tester, shares: shares, brightness: brightness);
      expect(find.text('Sharing live with 1'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'Wei Jie Tan · until 5:41\sPM')),
        findsOneWidget,
      );

      await shares.stop('aisyah');
      await tester.pumpAndSettle();
      expect(find.text('Not sharing your location'), findsOneWidget);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(find.byType(ShareSheet), findsOneWidget);
    });
  }

  testWidgets('Stop, Undo brings the same share back', (tester) async {
    final shares = FakeShares([_sharing()]);
    await _friends(tester, shares: shares);

    // The banner reads as text, with Stop as its own button.
    final stop = tester.getSemantics(find.bySemanticsLabel('Stop sharing'));
    expect(stop.label, 'Stop sharing');
    expect(stop.flagsCollection.isButton, isTrue);
    await tester.tap(find.bySemanticsLabel('Stop sharing'));
    await tester.pumpAndSettle();
    expect(shares.byOwner, isEmpty);
    expect(find.text('Location sharing stopped'), findsOneWidget);
    expect(find.text('Not sharing your location'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final back = shares.byOwner['aisyah']!;
    expect(back.audienceIds, ['weijie']);
    expect(back.expiresAt, _sharing().expiresAt);
    expect(find.text('Sharing live with 1'), findsOneWidget);
    expect(find.text('Location sharing stopped'), findsNothing);
  });

  testWidgets('the toast goes by itself', (tester) async {
    await _friends(tester, shares: FakeShares([_sharing()]));
    await tester.tap(find.bySemanticsLabel('Stop sharing'));
    await tester.pumpAndSettle();
    expect(find.text('Location sharing stopped'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Location sharing stopped'), findsNothing);
  });

  testWidgets('Undo after the end time does not restart it', (tester) async {
    final clock = _At(_nine);
    final shares = FakeShares([_sharing(left: const Duration(seconds: 2))]);
    await _friends(tester, shares: shares, clock: clock);
    await tester.tap(find.bySemanticsLabel('Stop sharing'));
    await tester.pumpAndSettle();
    clock.time = _nine.add(const Duration(seconds: 3));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(shares.byOwner, isEmpty);
  });

  testWidgets('stopping from the sheet also offers Undo', (tester) async {
    await _friends(tester, shares: FakeShares([_sharing()]));
    await tester.tap(find.byType(CtFab));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop sharing now'));
    await tester.pumpAndSettle();
    expect(find.byType(ShareSheet), findsNothing);
    expect(find.text('Location sharing stopped'), findsOneWidget);
  });

  group('compact banner (navigation)', () {
    Future<void> pumpBanner(WidgetTester tester, Share? share) =>
        tester.pumpWidget(
          ProviderScope(
            overrides: [activeShareProvider.overrideWithValue(share)],
            child: MaterialApp(
              theme: buildLightTheme(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: Center(child: SharingBanner(compact: true)),
              ),
            ),
          ),
        );

    testWidgets('hidden while not sharing', (tester) async {
      await pumpBanner(tester, null);
      expect(find.text('Stop'), findsNothing);
    });

    testWidgets('while sharing: Stop sized for driving', (tester) async {
      await pumpBanner(tester, _sharing());
      expect(find.text('Sharing live'), findsOneWidget);
      final stop = find.bySemanticsLabel('Stop sharing');
      expect(tester.getSize(stop).height, greaterThanOrEqualTo(56));
    });
  });
}
