// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dependencies.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(clock)
final clockProvider = ClockProvider._();

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'55214d6539f7396a3ae1aa23b06eea79fdac0ebe';

@ProviderFor(positionSource)
final positionSourceProvider = PositionSourceProvider._();

final class PositionSourceProvider
    extends $FunctionalProvider<PositionSource, PositionSource, PositionSource>
    with $Provider<PositionSource> {
  PositionSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'positionSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$positionSourceHash();

  @$internal
  @override
  $ProviderElement<PositionSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PositionSource create(Ref ref) {
    return positionSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PositionSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PositionSource>(value),
    );
  }
}

String _$positionSourceHash() => r'b8e0c780aa07dcbc8e592cb05742a176cb9dc076';

/// Fixes for sharing, which carry on in the background behind a visible
/// notification.

@ProviderFor(sharingPositionSource)
final sharingPositionSourceProvider = SharingPositionSourceProvider._();

/// Fixes for sharing, which carry on in the background behind a visible
/// notification.

final class SharingPositionSourceProvider
    extends $FunctionalProvider<PositionSource, PositionSource, PositionSource>
    with $Provider<PositionSource> {
  /// Fixes for sharing, which carry on in the background behind a visible
  /// notification.
  SharingPositionSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharingPositionSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharingPositionSourceHash();

  @$internal
  @override
  $ProviderElement<PositionSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PositionSource create(Ref ref) {
    return sharingPositionSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PositionSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PositionSource>(value),
    );
  }
}

String _$sharingPositionSourceHash() =>
    r'5988a8bf45bda5a0f5af8b537c1fb3474c0080dd';

@ProviderFor(connectivity)
final connectivityProvider = ConnectivityProvider._();

final class ConnectivityProvider
    extends $FunctionalProvider<Connectivity, Connectivity, Connectivity>
    with $Provider<Connectivity> {
  ConnectivityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityHash();

  @$internal
  @override
  $ProviderElement<Connectivity> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Connectivity create(Ref ref) {
    return connectivity(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Connectivity value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Connectivity>(value),
    );
  }
}

String _$connectivityHash() => r'ca5d398526794e812950290a753edca1fe48fe72';

@ProviderFor(batteryLevel)
final batteryLevelProvider = BatteryLevelProvider._();

final class BatteryLevelProvider
    extends $FunctionalProvider<BatteryLevel, BatteryLevel, BatteryLevel>
    with $Provider<BatteryLevel> {
  BatteryLevelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'batteryLevelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$batteryLevelHash();

  @$internal
  @override
  $ProviderElement<BatteryLevel> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BatteryLevel create(Ref ref) {
    return batteryLevel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BatteryLevel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BatteryLevel>(value),
    );
  }
}

String _$batteryLevelHash() => r'61fa1e97b64c3ff110f6613f47afc89fbcec18b9';

/// Loaded once in `main` before the app starts, so reads are synchronous.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Loaded once in `main` before the app starts, so reads are synchronous.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// Loaded once in `main` before the app starts, so reads are synchronous.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'3223738ee8fa1d361c6e2f5b192a32337fc54b24';

@ProviderFor(locationPermissionRepository)
final locationPermissionRepositoryProvider =
    LocationPermissionRepositoryProvider._();

final class LocationPermissionRepositoryProvider
    extends
        $FunctionalProvider<
          LocationPermissionRepository,
          LocationPermissionRepository,
          LocationPermissionRepository
        >
    with $Provider<LocationPermissionRepository> {
  LocationPermissionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationPermissionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationPermissionRepositoryHash();

  @$internal
  @override
  $ProviderElement<LocationPermissionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocationPermissionRepository create(Ref ref) {
    return locationPermissionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocationPermissionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocationPermissionRepository>(value),
    );
  }
}

String _$locationPermissionRepositoryHash() =>
    r'41636b45e5fb98d871e7128954785d8e0eb68877';

@ProviderFor(dio)
final dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'897c48fcc7ac596eb6ceb01a4e25c8406bec13be';

@ProviderFor(placeSearchRepository)
final placeSearchRepositoryProvider = PlaceSearchRepositoryProvider._();

final class PlaceSearchRepositoryProvider
    extends
        $FunctionalProvider<
          PlaceSearchRepository,
          PlaceSearchRepository,
          PlaceSearchRepository
        >
    with $Provider<PlaceSearchRepository> {
  PlaceSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'placeSearchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$placeSearchRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlaceSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlaceSearchRepository create(Ref ref) {
    return placeSearchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaceSearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaceSearchRepository>(value),
    );
  }
}

String _$placeSearchRepositoryHash() =>
    r'a1d231d6e7681f95234df79bc6ea687548bfdf25';

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'4e7ad915dc00f747ccbe721b8dd2c4e028e33121';

@ProviderFor(recentSearchRepository)
final recentSearchRepositoryProvider = RecentSearchRepositoryProvider._();

final class RecentSearchRepositoryProvider
    extends
        $FunctionalProvider<
          RecentSearchRepository,
          RecentSearchRepository,
          RecentSearchRepository
        >
    with $Provider<RecentSearchRepository> {
  RecentSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecentSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecentSearchRepository create(Ref ref) {
    return recentSearchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecentSearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecentSearchRepository>(value),
    );
  }
}

String _$recentSearchRepositoryHash() =>
    r'992b5a12e733cc3877efaac0d7be7e85f88c2350';

@ProviderFor(savedPlaceRepository)
final savedPlaceRepositoryProvider = SavedPlaceRepositoryProvider._();

final class SavedPlaceRepositoryProvider
    extends
        $FunctionalProvider<
          SavedPlaceRepository,
          SavedPlaceRepository,
          SavedPlaceRepository
        >
    with $Provider<SavedPlaceRepository> {
  SavedPlaceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedPlaceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedPlaceRepositoryHash();

  @$internal
  @override
  $ProviderElement<SavedPlaceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SavedPlaceRepository create(Ref ref) {
    return savedPlaceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedPlaceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedPlaceRepository>(value),
    );
  }
}

String _$savedPlaceRepositoryHash() =>
    r'8d4a5481a4d414791f54d88ec8ef14ea515a139d';

/// Cached for 60 s per trip (PRD §9).

@ProviderFor(routesRepository)
final routesRepositoryProvider = RoutesRepositoryProvider._();

/// Cached for 60 s per trip (PRD §9).

final class RoutesRepositoryProvider
    extends
        $FunctionalProvider<
          RoutesRepository,
          RoutesRepository,
          RoutesRepository
        >
    with $Provider<RoutesRepository> {
  /// Cached for 60 s per trip (PRD §9).
  RoutesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routesRepositoryHash();

  @$internal
  @override
  $ProviderElement<RoutesRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RoutesRepository create(Ref ref) {
    return routesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutesRepository>(value),
    );
  }
}

String _$routesRepositoryHash() => r'0fc9a0bd870cb6d25c122ce4598fae48fa949f1e';

@ProviderFor(travelTimeRepository)
final travelTimeRepositoryProvider = TravelTimeRepositoryProvider._();

final class TravelTimeRepositoryProvider
    extends
        $FunctionalProvider<
          TravelTimeRepository,
          TravelTimeRepository,
          TravelTimeRepository
        >
    with $Provider<TravelTimeRepository> {
  TravelTimeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'travelTimeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$travelTimeRepositoryHash();

  @$internal
  @override
  $ProviderElement<TravelTimeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TravelTimeRepository create(Ref ref) {
    return travelTimeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TravelTimeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TravelTimeRepository>(value),
    );
  }
}

String _$travelTimeRepositoryHash() =>
    r'8d6d11c470a717a81b172e81f1498a9e6e84e400';

@ProviderFor(speedLimitRepository)
final speedLimitRepositoryProvider = SpeedLimitRepositoryProvider._();

final class SpeedLimitRepositoryProvider
    extends
        $FunctionalProvider<
          SpeedLimitRepository,
          SpeedLimitRepository,
          SpeedLimitRepository
        >
    with $Provider<SpeedLimitRepository> {
  SpeedLimitRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speedLimitRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speedLimitRepositoryHash();

  @$internal
  @override
  $ProviderElement<SpeedLimitRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SpeedLimitRepository create(Ref ref) {
    return speedLimitRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeedLimitRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeedLimitRepository>(value),
    );
  }
}

String _$speedLimitRepositoryHash() =>
    r'e8a80e5a76c3c8c6bb06343a600be6f96ce9cc4e';

@ProviderFor(nearbyParkingRepository)
final nearbyParkingRepositoryProvider = NearbyParkingRepositoryProvider._();

final class NearbyParkingRepositoryProvider
    extends
        $FunctionalProvider<
          NearbyParkingRepository,
          NearbyParkingRepository,
          NearbyParkingRepository
        >
    with $Provider<NearbyParkingRepository> {
  NearbyParkingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nearbyParkingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nearbyParkingRepositoryHash();

  @$internal
  @override
  $ProviderElement<NearbyParkingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NearbyParkingRepository create(Ref ref) {
    return nearbyParkingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NearbyParkingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NearbyParkingRepository>(value),
    );
  }
}

String _$nearbyParkingRepositoryHash() =>
    r'dc47afaee0ed17e702aeae00bfcd58382c8b0d7a';

/// Whether Firebase started in this build (see `initFirebase`).

@ProviderFor(firebaseReady)
final firebaseReadyProvider = FirebaseReadyProvider._();

/// Whether Firebase started in this build (see `initFirebase`).

final class FirebaseReadyProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether Firebase started in this build (see `initFirebase`).
  FirebaseReadyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firebaseReadyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firebaseReadyHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return firebaseReady(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$firebaseReadyHash() => r'38c7dec60f80896bce1c13d65a141173c0ba440b';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'28dafedc00b1900ffbaea8d163d77757aac70562';

@ProviderFor(profileRepository)
final profileRepositoryProvider = ProfileRepositoryProvider._();

final class ProfileRepositoryProvider
    extends
        $FunctionalProvider<
          ProfileRepository,
          ProfileRepository,
          ProfileRepository
        >
    with $Provider<ProfileRepository> {
  ProfileRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProfileRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProfileRepository create(Ref ref) {
    return profileRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileRepository>(value),
    );
  }
}

String _$profileRepositoryHash() => r'9015e08c966b461bf1d29e4d2731c1a8302a2881';

@ProviderFor(friendsRepository)
final friendsRepositoryProvider = FriendsRepositoryProvider._();

final class FriendsRepositoryProvider
    extends
        $FunctionalProvider<
          FriendsRepository,
          FriendsRepository,
          FriendsRepository
        >
    with $Provider<FriendsRepository> {
  FriendsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'friendsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$friendsRepositoryHash();

  @$internal
  @override
  $ProviderElement<FriendsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FriendsRepository create(Ref ref) {
    return friendsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FriendsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FriendsRepository>(value),
    );
  }
}

String _$friendsRepositoryHash() => r'515c12fe8a422bb23200aaa4bfc6423b4d553b44';

@ProviderFor(shareRepository)
final shareRepositoryProvider = ShareRepositoryProvider._();

final class ShareRepositoryProvider
    extends
        $FunctionalProvider<ShareRepository, ShareRepository, ShareRepository>
    with $Provider<ShareRepository> {
  ShareRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareRepositoryHash();

  @$internal
  @override
  $ProviderElement<ShareRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShareRepository create(Ref ref) {
    return shareRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShareRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShareRepository>(value),
    );
  }
}

String _$shareRepositoryHash() => r'e8056024f20711470a1b8c3256fe616de033ba27';

@ProviderFor(livePositionRepository)
final livePositionRepositoryProvider = LivePositionRepositoryProvider._();

final class LivePositionRepositoryProvider
    extends
        $FunctionalProvider<
          LivePositionRepository,
          LivePositionRepository,
          LivePositionRepository
        >
    with $Provider<LivePositionRepository> {
  LivePositionRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'livePositionRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$livePositionRepositoryHash();

  @$internal
  @override
  $ProviderElement<LivePositionRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LivePositionRepository create(Ref ref) {
    return livePositionRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LivePositionRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LivePositionRepository>(value),
    );
  }
}

String _$livePositionRepositoryHash() =>
    r'e687b152bf7cf6246b125d16bd1184613ceb588d';
