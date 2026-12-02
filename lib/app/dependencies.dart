import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ctrlgo/app/env.dart';
import 'package:ctrlgo/core/db/app_database.dart';
import 'package:ctrlgo/core/device/battery.dart';
import 'package:ctrlgo/core/location/geolocator_permission_repository.dart';
import 'package:ctrlgo/core/location/geolocator_position_source.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/location/position_source.dart';
import 'package:ctrlgo/core/network/connectivity.dart';
import 'package:ctrlgo/core/time/clock.dart';
import 'package:ctrlgo/features/auth/data/firebase_auth_repository.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/data/firestore_friends_repository.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/navigation/data/google_roads_speed_limits.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/places/data/google_nearby_parking.dart';
import 'package:ctrlgo/features/places/domain/parking.dart';
import 'package:ctrlgo/features/routes/data/google_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/cached_routes_repository.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/domain/travel_time_repository.dart';
import 'package:ctrlgo/features/saved/data/drift_saved_place_repository.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/search/data/drift_recent_search_repository.dart';
import 'package:ctrlgo/features/search/data/google_places_repository.dart';
import 'package:ctrlgo/features/search/domain/place_search_repository.dart';
import 'package:ctrlgo/features/search/domain/recent_search.dart';
import 'package:ctrlgo/features/sharing/data/firestore_live_position_repository.dart';
import 'package:ctrlgo/features/sharing/data/firestore_share_repository.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'dependencies.g.dart';

// The app's time, location and network. Tests override these providers
// with fakes (e.g. SimulatedPositionSource replaying a recorded drive);
// logic never reaches for DateTime.now() or geolocator itself.

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const SystemClock();

@Riverpod(keepAlive: true)
PositionSource positionSource(Ref ref) => const GeolocatorPositionSource();

/// Fixes for sharing, which carry on in the background behind a visible
/// notification.
@Riverpod(keepAlive: true)
PositionSource sharingPositionSource(Ref ref) {
  // shortcut: English notification text, as the app has only English;
  // follow the device locale when Bahasa Melayu lands (Phase 6).
  final l10n = lookupAppLocalizations(const Locale('en'));
  return GeolocatorPositionSource.background(
    notification: (
      title: l10n.sharingNotificationTitle,
      text: l10n.sharingNotificationText,
    ),
  );
}

@Riverpod(keepAlive: true)
Connectivity connectivity(Ref ref) => const AlwaysOnline();

@Riverpod(keepAlive: true)
BatteryLevel batteryLevel(Ref ref) => DeviceBatteryLevel();

/// Loaded once in `main` before the app starts, so reads are synchronous.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) =>
    throw UnimplementedError('Override in main (or a test).');

@Riverpod(keepAlive: true)
LocationPermissionRepository locationPermissionRepository(Ref ref) =>
    GeolocatorPermissionRepository(ref.watch(sharedPreferencesProvider));

@Riverpod(keepAlive: true)
Dio dio(Ref ref) => Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

@Riverpod(keepAlive: true)
PlaceSearchRepository placeSearchRepository(Ref ref) => GooglePlacesRepository(
  ref.watch(dioProvider),
  apiKey: Env.mapsApiKey,
  appHeaders: Env.mapsAppHeaders,
);

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase(driftDatabase(name: 'ctrlgo'));
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
RecentSearchRepository recentSearchRepository(Ref ref) =>
    DriftRecentSearchRepository(
      ref.watch(appDatabaseProvider),
      ref.watch(clockProvider),
    );

@Riverpod(keepAlive: true)
SavedPlaceRepository savedPlaceRepository(Ref ref) =>
    DriftSavedPlaceRepository(ref.watch(appDatabaseProvider));

/// Cached for 60 s per trip (PRD §9).
@Riverpod(keepAlive: true)
RoutesRepository routesRepository(Ref ref) => CachedRoutesRepository(
  GoogleRoutesRepository(
    ref.watch(dioProvider),
    apiKey: Env.mapsApiKey,
    appHeaders: Env.mapsAppHeaders,
  ),
  ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
TravelTimeRepository travelTimeRepository(Ref ref) =>
    RoutesTravelTime(ref.watch(routesRepositoryProvider));

@Riverpod(keepAlive: true)
SpeedLimitRepository speedLimitRepository(Ref ref) => GoogleRoadsSpeedLimits(
  ref.watch(dioProvider),
  apiKey: Env.mapsApiKey,
  appHeaders: Env.mapsAppHeaders,
);

@Riverpod(keepAlive: true)
NearbyParkingRepository nearbyParkingRepository(Ref ref) => GoogleNearbyParking(
  ref.watch(dioProvider),
  apiKey: Env.mapsApiKey,
  appHeaders: Env.mapsAppHeaders,
);

/// Whether Firebase started in this build (see `initFirebase`).
@Riverpod(keepAlive: true)
bool firebaseReady(Ref ref) => false;

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => ref.watch(firebaseReadyProvider)
    ? FirebaseAuthRepository(
        FirebaseAuth.instance,
        // Only the emulators accept made-up accounts.
        canSignInForTesting: Env.firebaseEmulatorHost.isNotEmpty,
      )
    : const UnavailableAuth();

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) => ref.watch(firebaseReadyProvider)
    ? FirestoreProfileRepository(FirebaseFirestore.instance)
    : const UnavailableProfiles();

@Riverpod(keepAlive: true)
FriendsRepository friendsRepository(Ref ref) => ref.watch(firebaseReadyProvider)
    ? FirestoreFriendsRepository(FirebaseFirestore.instance)
    : const UnavailableFriends();

@Riverpod(keepAlive: true)
ShareRepository shareRepository(Ref ref) => ref.watch(firebaseReadyProvider)
    ? FirestoreShareRepository(FirebaseFirestore.instance)
    : const UnavailableShares();

@Riverpod(keepAlive: true)
LivePositionRepository livePositionRepository(Ref ref) =>
    ref.watch(firebaseReadyProvider)
    ? FirestoreLivePositionRepository(FirebaseFirestore.instance)
    : const UnavailableLivePositions();
