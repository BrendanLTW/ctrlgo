import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/auth/presentation/profile_screen.dart';
import 'package:ctrlgo/features/auth/presentation/sign_in_screen.dart';
import 'package:ctrlgo/features/auth/presentation/username_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_accounts.dart';
import '../../helpers/pump_app.dart';

const _aisyah = Account(uid: 'aisyah', displayName: 'Aisyah Rahman');

Future<void> _openProfile(
  WidgetTester tester, {
  FakeAuth? auth,
  FakeProfiles? profiles,
  Brightness brightness = Brightness.light,
}) async {
  await pumpApp(tester, auth: auth, profiles: profiles, brightness: brightness);
  await tester.tap(
    find.descendant(
      of: find.byType(CtNavBar),
      matching: find.bySemanticsLabel('Profile'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(ProfileScreen), findsOneWidget);
}

Future<void> _type(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField), name);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('signed out: Profile offers sign-in ($brightness)', (
      tester,
    ) async {
      await _openProfile(tester, brightness: brightness);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
    });
  }

  testWidgets('new account: sign in, choose a username, see it on Profile', (
    tester,
  ) async {
    final profiles = FakeProfiles();
    await _openProfile(
      tester,
      auth: FakeAuth(nextSignIn: _aisyah),
      profiles: profiles,
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.byType(UsernameScreen), findsOneWidget);
    await _type(tester, 'Aisyah.R');
    expect(find.text('@aisyah.r is available'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Aisyah Rahman'), findsOneWidget);
    expect(find.text('@aisyah.r'), findsOneWidget);
    expect(profiles.taken, {'aisyah.r'});
  });

  testWidgets('returning account goes straight back', (tester) async {
    await _openProfile(
      tester,
      auth: FakeAuth(nextSignIn: _aisyah),
      profiles: FakeProfiles([
        const Profile(
          uid: 'aisyah',
          displayName: 'Aisyah Rahman',
          username: 'aisyah.r',
        ),
      ]),
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Apple'));
    await tester.pumpAndSettle();

    expect(find.byType(UsernameScreen), findsNothing);
    expect(find.text('@aisyah.r'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('username: rules first, then taken', (tester) async {
    await _openProfile(
      tester,
      auth: FakeAuth(signedIn: _aisyah),
      profiles: FakeProfiles([
        const Profile(
          uid: 'weijie',
          displayName: 'Wei Jie',
          username: 'weijie',
        ),
      ]),
    );
    // Signed in without a username: Profile asks to finish.
    await tester.tap(find.text('Choose your username'));
    await tester.pumpAndSettle();

    Finder continueButton() => find.widgetWithText(FilledButton, 'Continue');
    bool enabled() =>
        tester.widget<FilledButton>(continueButton()).onPressed != null;

    await _type(tester, 'ai');
    expect(find.text('At least 3 characters'), findsOneWidget);
    expect(enabled(), isFalse);

    await _type(tester, 'ai syah');
    expect(
      find.text('Only letters, numbers, dots and underscores'),
      findsOneWidget,
    );

    await _type(tester, 'WeiJie');
    expect(find.text("That one's taken"), findsOneWidget);
    expect(enabled(), isFalse);

    await _type(tester, 'aisyah');
    expect(enabled(), isTrue);
  });

  testWidgets('a name taken between check and claim is said', (tester) async {
    final profiles = FakeProfiles();
    await _openProfile(
      tester,
      auth: FakeAuth(signedIn: _aisyah),
      profiles: profiles,
    );
    await tester.tap(find.text('Choose your username'));
    await tester.pumpAndSettle();
    await _type(tester, 'aisyah');
    profiles.taken.add('aisyah');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(UsernameScreen), findsOneWidget);
    expect(find.text("That one's taken"), findsOneWidget);
  });

  testWidgets('no Firebase in this build: sign-in says so', (tester) async {
    await _openProfile(tester, auth: FakeAuth()..available = false);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Accounts aren't set up"), findsOneWidget);
    final google = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue with Google'),
    );
    expect(google.onPressed, isNull);
  });
}
