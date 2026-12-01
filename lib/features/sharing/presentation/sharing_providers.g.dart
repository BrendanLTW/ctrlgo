// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sharing_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Your share as stored, which may have ended moments ago.

@ProviderFor(myShare)
final myShareProvider = MyShareProvider._();

/// Your share as stored, which may have ended moments ago.

final class MyShareProvider
    extends $FunctionalProvider<AsyncValue<Share?>, Share?, Stream<Share?>>
    with $FutureModifier<Share?>, $StreamProvider<Share?> {
  /// Your share as stored, which may have ended moments ago.
  MyShareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myShareProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myShareHash();

  @$internal
  @override
  $StreamProviderElement<Share?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Share?> create(Ref ref) {
    return myShare(ref);
  }
}

String _$myShareHash() => r'6294d5f7b9f574c1a0c89a0f7904028695d40553';

/// Your share while it's running: null once it ends, even before the
/// server deletes it. Re-checks at the expiry time.

@ProviderFor(activeShare)
final activeShareProvider = ActiveShareProvider._();

/// Your share while it's running: null once it ends, even before the
/// server deletes it. Re-checks at the expiry time.

final class ActiveShareProvider
    extends $FunctionalProvider<Share?, Share?, Share?>
    with $Provider<Share?> {
  /// Your share while it's running: null once it ends, even before the
  /// server deletes it. Re-checks at the expiry time.
  ActiveShareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeShareProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeShareHash();

  @$internal
  @override
  $ProviderElement<Share?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Share? create(Ref ref) {
    return activeShare(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Share? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Share?>(value),
    );
  }
}

String _$activeShareHash() => r'd1f801116f30ce80dec003bcaeaecb90e91d9992';
