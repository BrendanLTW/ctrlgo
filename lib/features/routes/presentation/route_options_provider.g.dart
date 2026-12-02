// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_options_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The options for [query]. No automatic retry: each attempt is a paid
/// request, and NoRoute has a Try again that calls `ref.invalidate`.

@ProviderFor(routeOptions)
final routeOptionsProvider = RouteOptionsFamily._();

/// The options for [query]. No automatic retry: each attempt is a paid
/// request, and NoRoute has a Try again that calls `ref.invalidate`.

final class RouteOptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RouteOption>>,
          List<RouteOption>,
          FutureOr<List<RouteOption>>
        >
    with
        $FutureModifier<List<RouteOption>>,
        $FutureProvider<List<RouteOption>> {
  /// The options for [query]. No automatic retry: each attempt is a paid
  /// request, and NoRoute has a Try again that calls `ref.invalidate`.
  RouteOptionsProvider._({
    required RouteOptionsFamily super.from,
    required RouteQuery super.argument,
  }) : super(
         retry: _noRetry,
         name: r'routeOptionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeOptionsHash();

  @override
  String toString() {
    return r'routeOptionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<RouteOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RouteOption>> create(Ref ref) {
    final argument = this.argument as RouteQuery;
    return routeOptions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RouteOptionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeOptionsHash() => r'ab82bda03861efd3eebd62f1b02e002eeee4b0c6';

/// The options for [query]. No automatic retry: each attempt is a paid
/// request, and NoRoute has a Try again that calls `ref.invalidate`.

final class RouteOptionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<RouteOption>>, RouteQuery> {
  RouteOptionsFamily._()
    : super(
        retry: _noRetry,
        name: r'routeOptionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The options for [query]. No automatic retry: each attempt is a paid
  /// request, and NoRoute has a Try again that calls `ref.invalidate`.

  RouteOptionsProvider call(RouteQuery query) =>
      RouteOptionsProvider._(argument: query, from: this);

  @override
  String toString() => r'routeOptionsProvider';
}
