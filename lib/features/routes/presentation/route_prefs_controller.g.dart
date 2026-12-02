// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_prefs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Avoid tolls, highways and ferries (US-5), kept on the device (PRD §7).

@ProviderFor(RoutePrefsController)
final routePrefsControllerProvider = RoutePrefsControllerProvider._();

/// Avoid tolls, highways and ferries (US-5), kept on the device (PRD §7).
final class RoutePrefsControllerProvider
    extends $NotifierProvider<RoutePrefsController, RoutePrefs> {
  /// Avoid tolls, highways and ferries (US-5), kept on the device (PRD §7).
  RoutePrefsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routePrefsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routePrefsControllerHash();

  @$internal
  @override
  RoutePrefsController create() => RoutePrefsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutePrefs value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutePrefs>(value),
    );
  }
}

String _$routePrefsControllerHash() =>
    r'2ea3a0db0fea04e5cac8723e16caca813ad19698';

/// Avoid tolls, highways and ferries (US-5), kept on the device (PRD §7).

abstract class _$RoutePrefsController extends $Notifier<RoutePrefs> {
  RoutePrefs build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RoutePrefs, RoutePrefs>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RoutePrefs, RoutePrefs>,
              RoutePrefs,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Car or motorcycle: what Routes opens on for driving (RoutePrefs'
/// Vehicle, the PRD's "default mode").

@ProviderFor(DefaultVehicle)
final defaultVehicleProvider = DefaultVehicleProvider._();

/// Car or motorcycle: what Routes opens on for driving (RoutePrefs'
/// Vehicle, the PRD's "default mode").
final class DefaultVehicleProvider
    extends $NotifierProvider<DefaultVehicle, TravelMode> {
  /// Car or motorcycle: what Routes opens on for driving (RoutePrefs'
  /// Vehicle, the PRD's "default mode").
  DefaultVehicleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultVehicleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultVehicleHash();

  @$internal
  @override
  DefaultVehicle create() => DefaultVehicle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TravelMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TravelMode>(value),
    );
  }
}

String _$defaultVehicleHash() => r'6b8ea7b0dc0ff8e0e2c70f7a340a6a4afe736eaf';

/// Car or motorcycle: what Routes opens on for driving (RoutePrefs'
/// Vehicle, the PRD's "default mode").

abstract class _$DefaultVehicle extends $Notifier<TravelMode> {
  TravelMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TravelMode, TravelMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TravelMode, TravelMode>,
              TravelMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
