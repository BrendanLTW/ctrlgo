import 'package:ctrlgo/app/app.dart';
import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/core/widgets/ct_fab.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers/fake_accounts.dart';
import '../test/helpers/fake_friends.dart';
import '../test/helpers/fake_live_positions.dart';
import '../test/helpers/fake_location_permission_repository.dart';
import '../test/helpers/fake_shares.dart';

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

/// Share → banner → Stop → Undo → Stop again (PLAN 3.7). The real app on a
/// device, with in-memory accounts, friends and shares in place of
/// Firebase, and a fixed position at Bangsar South.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('share, see the banner, stop, undo, stop again', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final here = SimulatedPositionSource.of([
      GeoPosition(lat: 3.1105, lng: 101.666, timestamp: DateTime.utc(2026)),
    ], clock: const SystemClock());
    final shares = FakeShares();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          locationPermissionRepositoryProvider.overrideWithValue(
            FakeLocationPermissionRepository(LocationAccess.whileUsing),
          ),
          positionSourceProvider.overrideWithValue(here),
          // No background service in the test: the same fixed position.
          sharingPositionSourceProvider.overrideWithValue(here),
          authRepositoryProvider.overrideWithValue(
            FakeAuth(signedIn: const Account(uid: 'aisyah')),
          ),
          profileRepositoryProvider.overrideWithValue(
            FakeProfiles([_aisyah, _weijie]),
          ),
          friendsRepositoryProvider.overrideWithValue(
            FakeFriends([_aisyah, _weijie])
              ..friendships.add(pairId('aisyah', 'weijie')),
          ),
          shareRepositoryProvider.overrideWithValue(shares),
          livePositionRepositoryProvider.overrideWithValue(FakeLivePositions()),
        ],
        child: const CtrlGoApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(CtNavBar),
        matching: find.bySemanticsLabel('Friends'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not sharing your location'), findsOneWidget);

    // Share live with Wei Jie for an hour.
    await tester.tap(find.byType(CtFab));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ShareSheet),
        matching: find.text('Wei Jie Tan'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share with 1 person'));
    await tester.pumpAndSettle();
    expect(find.text('You’re sharing your location'), findsOneWidget);
    // Close the sheet by tapping the map above it.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // The banner says so.
    expect(find.text('Sharing live with 1'), findsOneWidget);
    expect(shares.byOwner['aisyah']!.audienceIds, ['weijie']);

    // Stop → toast; Undo → sharing again.
    await tester.tap(find.bySemanticsLabel('Stop sharing'));
    await tester.pumpAndSettle();
    expect(find.text('Location sharing stopped'), findsOneWidget);
    expect(find.text('Not sharing your location'), findsOneWidget);
    expect(shares.byOwner, isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Sharing live with 1'), findsOneWidget);
    expect(shares.byOwner['aisyah']!.audienceIds, ['weijie']);

    // Stop again, and let the toast go.
    await tester.tap(find.bySemanticsLabel('Stop sharing'));
    await tester.pumpAndSettle();
    expect(shares.byOwner, isEmpty);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Location sharing stopped'), findsNothing);
    expect(find.text('Not sharing your location'), findsOneWidget);
  });
}
