// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'navigation_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The active navigation, or null. Kept alive so the drive survives
/// leaving the Navigate screen for the route overview.

@ProviderFor(NavigationSession)
final navigationSessionProvider = NavigationSessionProvider._();

/// The active navigation, or null. Kept alive so the drive survives
/// leaving the Navigate screen for the route overview.
final class NavigationSessionProvider
    extends $NotifierProvider<NavigationSession, NavSession?> {
  /// The active navigation, or null. Kept alive so the drive survives
  /// leaving the Navigate screen for the route overview.
  NavigationSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'navigationSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$navigationSessionHash();

  @$internal
  @override
  NavigationSession create() => NavigationSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NavSession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NavSession?>(value),
    );
  }
}

String _$navigationSessionHash() => r'414705dbad74a3ebc0f408b403b2ffd3cf8fbdc3';

/// The active navigation, or null. Kept alive so the drive survives
/// leaving the Navigate screen for the route overview.

abstract class _$NavigationSession extends $Notifier<NavSession?> {
  NavSession? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NavSession?, NavSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NavSession?, NavSession?>,
              NavSession?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
