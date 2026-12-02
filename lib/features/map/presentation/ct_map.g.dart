// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ct_map.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Both map styles (DESIGN §2.3), loaded together so a theme switch swaps
/// the style at once instead of flashing Google's default look.

@ProviderFor(mapStyles)
final mapStylesProvider = MapStylesProvider._();

/// Both map styles (DESIGN §2.3), loaded together so a theme switch swaps
/// the style at once instead of flashing Google's default look.

final class MapStylesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<Brightness, String>>,
          Map<Brightness, String>,
          FutureOr<Map<Brightness, String>>
        >
    with
        $FutureModifier<Map<Brightness, String>>,
        $FutureProvider<Map<Brightness, String>> {
  /// Both map styles (DESIGN §2.3), loaded together so a theme switch swaps
  /// the style at once instead of flashing Google's default look.
  MapStylesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mapStylesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mapStylesHash();

  @$internal
  @override
  $FutureProviderElement<Map<Brightness, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<Brightness, String>> create(Ref ref) {
    return mapStyles(ref);
  }
}

String _$mapStylesHash() => r'53600dd104e86aa1e9aae4d216a2af9b5e90ee18';

/// Whether this build has a Maps key. Without one (no `env.json`), the
/// Google Maps SDK aborts the app on iOS as soon as a map is created, so
/// maps show a notice instead. Tests override this with their fake map.

@ProviderFor(mapsAvailable)
final mapsAvailableProvider = MapsAvailableProvider._();

/// Whether this build has a Maps key. Without one (no `env.json`), the
/// Google Maps SDK aborts the app on iOS as soon as a map is created, so
/// maps show a notice instead. Tests override this with their fake map.

final class MapsAvailableProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether this build has a Maps key. Without one (no `env.json`), the
  /// Google Maps SDK aborts the app on iOS as soon as a map is created, so
  /// maps show a notice instead. Tests override this with their fake map.
  MapsAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mapsAvailableProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mapsAvailableHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return mapsAvailable(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$mapsAvailableHash() => r'8fe1781469081a324f4acacbbdd6f77bebc46687';
