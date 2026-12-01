import 'dart:async';

import 'package:ctrlgo/app/router.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/add_friend_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friend_manage_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friends_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/fake_friends.dart';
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
const _hafiz = Profile(
  uid: 'hafiz',
  displayName: 'Hafiz Ismail',
  username: 'hafiz',
);

/// Aisyah, signed in with a username, on the Friends tab.
Future<FakeFriends> _pumpFriends(
  WidgetTester tester, {
  FakeFriends? friends,
  Brightness brightness = Brightness.light,
  bool signedIn = true,
}) async {
  final fake = friends ?? FakeFriends([_aisyah, _weijie, _hafiz]);
  await pumpApp(
    tester,
    brightness: brightness,
    auth: FakeAuth(
      signedIn: signedIn
          ? Account(uid: _aisyah.uid, displayName: _aisyah.displayName)
          : null,
    ),
    profiles: FakeProfiles([_aisyah, _weijie, _hafiz]),
    friends: fake,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Friends'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(FriendsScreen), findsOneWidget);
  return fake;
}

void main() {
  group('FriendsEmpty', () {
    for (final brightness in Brightness.values) {
      testWidgets('no friends yet: why, then Add friends ($brightness)', (
        tester,
      ) async {
        await _pumpFriends(tester, brightness: brightness);
        expect(find.text('Find your people'), findsOneWidget);
        expect(find.text('You choose who and how long'), findsOneWidget);
        expect(find.text('Invite with a link'), findsOneWidget);

        await tester.tap(find.text('Add friends'));
        await tester.pumpAndSettle();
        expect(find.byType(AddFriendScreen), findsOneWidget);
      });
    }

    testWidgets('signed out: sign in first, no invite', (tester) async {
      await _pumpFriends(tester, signedIn: false);
      expect(find.text('Sign in to add friends'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Invite with a link'), findsNothing);
    });
  });

  group('Friends', () {
    FakeFriends withPeople() {
      final f = FakeFriends([_aisyah, _weijie, _hafiz])
        ..friendships.add(pairId('aisyah', 'weijie'))
        ..requests['hafiz_aisyah'] = 'pending';
      return f;
    }

    for (final brightness in Brightness.values) {
      testWidgets('requests and friends ($brightness)', (tester) async {
        await _pumpFriends(
          tester,
          friends: withPeople(),
          brightness: brightness,
        );
        expect(find.text('REQUESTS'), findsOneWidget);
        expect(find.text('Hafiz Ismail'), findsOneWidget);
        expect(find.text('FRIENDS · 1'), findsOneWidget);
        expect(find.text('Wei Jie Tan'), findsOneWidget);
        expect(find.bySemanticsLabel('Accept Hafiz Ismail'), findsOneWidget);
      });
    }

    testWidgets('accepting moves them to friends', (tester) async {
      final friends = await _pumpFriends(tester, friends: withPeople());
      await tester.tap(find.bySemanticsLabel('Accept Hafiz Ismail'));
      await tester.pumpAndSettle();

      expect(find.text('REQUESTS'), findsNothing);
      expect(find.text('FRIENDS · 2'), findsOneWidget);
      expect(friends.friendships, contains(pairId('aisyah', 'hafiz')));
    });

    testWidgets('declining hides the request', (tester) async {
      final friends = await _pumpFriends(tester, friends: withPeople());
      await tester.tap(find.bySemanticsLabel('Decline Hafiz Ismail'));
      await tester.pumpAndSettle();

      expect(find.text('Hafiz Ismail'), findsNothing);
      expect(friends.requests['hafiz_aisyah'], 'declined');
    });

    testWidgets('remove a friend, after confirming', (tester) async {
      final friends = await _pumpFriends(tester, friends: withPeople());
      await tester.tap(find.bySemanticsLabel('Wei Jie Tan, friend settings'));
      await tester.pumpAndSettle();
      expect(find.byType(FriendManageScreen), findsOneWidget);
      expect(find.text('@weijie.t · friends since Mar 2025'), findsOneWidget);

      await tester.tap(find.text('Remove friend'));
      await tester.pumpAndSettle();
      expect(find.text('Remove Wei Jie Tan?'), findsOneWidget);
      // Cancel changes nothing.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(friends.friendships, isNotEmpty);

      await tester.tap(find.text('Remove friend'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();

      expect(find.byType(FriendsScreen), findsOneWidget);
      expect(find.text('Wei Jie Tan'), findsNothing);
      expect(friends.friendships, isEmpty);
    });

    testWidgets('block a friend', (tester) async {
      final friends = await _pumpFriends(tester, friends: withPeople());
      await tester.tap(find.bySemanticsLabel('Wei Jie Tan, friend settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Block Wei Jie Tan'));
      await tester.pumpAndSettle();
      expect(find.textContaining('We won’t tell them'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Block'));
      await tester.pumpAndSettle();

      expect(friends.blocks, {'aisyah_weijie'});
      expect(friends.friendships, isEmpty);
    });
  });

  group('AddFriend', () {
    Future<void> openAdd(WidgetTester tester, FakeFriends friends) async {
      await _pumpFriends(tester, friends: friends);
      await tester.tap(find.text('Add friends'));
      await tester.pumpAndSettle();
    }

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    for (final brightness in Brightness.values) {
      testWidgets('your ID, scan and invite ($brightness)', (tester) async {
        await pumpApp(
          tester,
          brightness: brightness,
          auth: FakeAuth(signedIn: const Account(uid: 'aisyah')),
          profiles: FakeProfiles([_aisyah]),
          friends: FakeFriends([_aisyah]),
        );
        await tester.pumpAndSettle();
        final router = ProviderScope.containerOf(
          tester.element(find.byType(Navigator).first),
        ).read(appRouterProvider);
        unawaited(router.push(addFriendRoute()));
        await tester.pumpAndSettle();
        expect(find.text('@aisyah.r'), findsOneWidget);
        expect(find.text('Scan code'), findsOneWidget);
        expect(find.text('Invite link'), findsOneWidget);
        // Contacts are dropped (PRD US-9).
        expect(find.textContaining('contacts'), findsNothing);
      });
    }

    testWidgets('find by username, then Add → Requested', (tester) async {
      final friends = FakeFriends([_aisyah, _weijie, _hafiz]);
      await openAdd(tester, friends);
      await search(tester, '@WeiJie.T');

      expect(find.text('Wei Jie Tan'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilledButton, 'Requested'), findsOneWidget);
      expect(friends.requests, {'aisyah_weijie': 'pending'});
    });

    testWidgets('someone who asked you can be accepted here', (tester) async {
      final friends = FakeFriends([_aisyah, _weijie])
        ..requests['weijie_aisyah'] = 'pending';
      await _pumpFriends(tester, friends: friends);
      final router = ProviderScope.containerOf(
        tester.element(find.byType(FriendsScreen)),
      ).read(appRouterProvider);
      unawaited(router.push(addFriendRoute('weijie.t')));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
      await tester.pumpAndSettle();
      expect(friends.friendships, {pairId('aisyah', 'weijie')});
      expect(find.widgetWithText(FilledButton, 'Friends'), findsOneWidget);
    });

    testWidgets('a declined request still reads Requested', (tester) async {
      final friends = FakeFriends([_aisyah, _weijie])
        ..requests['aisyah_weijie'] = 'declined';
      await openAdd(tester, friends);
      await search(tester, 'weijie.t');
      expect(find.widgetWithText(FilledButton, 'Requested'), findsOneWidget);
    });

    testWidgets('nobody by that name', (tester) async {
      await openAdd(tester, FakeFriends([_aisyah]));
      await search(tester, 'nobody');
      expect(find.text('No one with that username'), findsOneWidget);
    });

    testWidgets('an invite link opens Add friend for that person', (
      tester,
    ) async {
      await _pumpFriends(tester);
      ProviderScope.containerOf(tester.element(find.byType(FriendsScreen)))
          .read(appRouterProvider)
          .go('/u/weijie.t');
      await tester.pumpAndSettle();

      expect(find.byType(AddFriendScreen), findsOneWidget);
      expect(find.text('Wei Jie Tan'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Add'), findsOneWidget);
    });
  });
}
