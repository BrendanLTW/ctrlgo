import 'package:ctrlgo/app/app.dart';
import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/device/battery.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/location/simulated_position_source.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/map/presentation/ct_map.dart';
import 'package:ctrlgo/features/map/presentation/location_puck.dart';
import 'package:ctrlgo/features/navigation/domain/voice_prompter.dart';
import 'package:ctrlgo/features/navigation/presentation/voice_guidance.dart';
import 'package:ctrlgo/features/routes/presentation/route_markers.dart';
import 'package:ctrlgo/features/sharing/presentation/friend_pins.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_accounts.dart';
import 'fake_friends.dart';
import 'fake_live_positions.dart';
import 'fake_location_permission_repository.dart';
import 'fake_maps_platform.dart';
import 'fake_recent_search_repository.dart';
import 'fake_routes.dart';
import 'fake_saved_places.dart';
import 'fake_shares.dart';
import 'fixtures.dart';

/// The fake installed by `flutter_test_config.dart`.
FakeMapsPlatform get fakeMaps =>
    GoogleMapsFlutterPlatform.instance as FakeMapsPlatform;

/// Pumps the whole app on a 390×844 phone with fake platform services.
/// Returns the permission fake so tests can drive and inspect it.
Future<FakeLocationPermissionRepository> pumpApp(
  WidgetTester tester, {
  LocationAccess access = LocationAccess.whileUsing,
  Brightness brightness = Brightness.light,
  PositionSource? positions,
  FixturePlaceSearchRepository? places,
  FakeRecentSearchRepository? recents,
  FakeSavedPlaceRepository? saved,
  FakeTravelTimes? travel,
  FixtureRoutesRepository? routes,
  Clock? clock,
  FakeAuth? auth,
  FakeProfiles? profiles,
  FakeFriends? friends,
  FakeShares? shares,
  PositionSource? sharingPositions,
  FakeLivePositions? livePositions,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  fakeMaps.cameraUpdates.clear();
  // A fresh, empty store per test (mute and the like).
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  final permissions = FakeLocationPermissionRepository(access);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        locationPermissionRepositoryProvider.overrideWithValue(permissions),
        positionSourceProvider.overrideWithValue(
          positions ??
              SimulatedPositionSource.of(const [], clock: const SystemClock()),
        ),
        sharingPositionSourceProvider.overrideWithValue(
          sharingPositions ??
              SimulatedPositionSource.of(const [], clock: const SystemClock()),
        ),
        recentSearchRepositoryProvider.overrideWithValue(
          recents ?? FakeRecentSearchRepository(),
        ),
        if (clock != null) clockProvider.overrideWithValue(clock),
        savedPlaceRepositoryProvider.overrideWithValue(
          saved ?? FakeSavedPlaceRepository(),
        ),
        routesRepositoryProvider.overrideWithValue(
          routes ?? FixtureRoutesRepository(),
        ),
        textToSpeechProvider.overrideWithValue(_SilentTts()),
        // The fake map stands in for a real key.
        mapsAvailableProvider.overrideWithValue(true),
        batteryLevelProvider.overrideWithValue(const _Battery()),
        authRepositoryProvider.overrideWithValue(auth ?? FakeAuth()),
        profileRepositoryProvider.overrideWithValue(profiles ?? FakeProfiles()),
        friendsRepositoryProvider.overrideWithValue(
          friends ?? FakeFriends(const []),
        ),
        shareRepositoryProvider.overrideWithValue(shares ?? FakeShares()),
        livePositionRepositoryProvider.overrideWithValue(
          livePositions ?? FakeLivePositions(),
        ),
        speedLimitRepositoryProvider.overrideWithValue(FixtureSpeedLimits()),
        nearbyParkingRepositoryProvider.overrideWithValue(FixtureParking()),
        routeMarkerPainterProvider.overrideWithValue(
          const FakeRouteMarkerPainter(),
        ),
        friendPinPainterProvider.overrideWithValue(const _PlainPins()),
        travelTimeRepositoryProvider.overrideWithValue(
          travel ?? FakeTravelTimes(),
        ),
        placeSearchRepositoryProvider.overrideWithValue(
          places ?? FixturePlaceSearchRepository(),
        ),
        // Painting the real puck needs real async; tests check it separately.
        puckIconsProvider.overrideWith(
          (ref) async => PuckIcons.all(BitmapDescriptor.defaultMarker),
        ),
      ],
      child: const CtrlGoApp(),
    ),
  );
  await tester.pumpAndSettle();
  return permissions;
}

/// No speech in widget tests; voice guidance has its own test.
class _SilentTts implements TextToSpeech {
  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

/// A phone at 64%.
class _Battery implements BatteryLevel {
  const new();

  @override
  Future<int?> percent() async => 64;
}

/// Plain markers: painting real pins needs real async.
class _PlainPins extends FriendPinPainter {
  const new();

  @override
  Future<PaintedPin> pin({
    required String initial,
    required ToneSet tone,
    required bool stale,
    required Brightness brightness,
    String? label,
  }) async =>
      (icon: BitmapDescriptor.defaultMarker, anchor: const Offset(0.5, 1));
}
