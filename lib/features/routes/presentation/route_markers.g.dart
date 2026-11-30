// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_markers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Paints the Routes map's markers. A provider so tests can swap in plain
/// markers: painting real ones needs real async.

@ProviderFor(routeMarkerPainter)
final routeMarkerPainterProvider = RouteMarkerPainterProvider._();

/// Paints the Routes map's markers. A provider so tests can swap in plain
/// markers: painting real ones needs real async.

final class RouteMarkerPainterProvider
    extends
        $FunctionalProvider<
          RouteMarkerPainter,
          RouteMarkerPainter,
          RouteMarkerPainter
        >
    with $Provider<RouteMarkerPainter> {
  /// Paints the Routes map's markers. A provider so tests can swap in plain
  /// markers: painting real ones needs real async.
  RouteMarkerPainterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routeMarkerPainterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routeMarkerPainterHash();

  @$internal
  @override
  $ProviderElement<RouteMarkerPainter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RouteMarkerPainter create(Ref ref) {
    return routeMarkerPainter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteMarkerPainter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteMarkerPainter>(value),
    );
  }
}

String _$routeMarkerPainterHash() =>
    r'83272d6738ac6a4b3a688bde54ce9a668bc7256e';
