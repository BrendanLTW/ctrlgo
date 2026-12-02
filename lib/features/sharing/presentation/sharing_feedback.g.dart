// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sharing_feedback.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The share just stopped, while its "Sharing stopped" toast offers Undo
/// (DESIGN §5: undo over confirm). Every Stop goes through here.

@ProviderFor(ShareStop)
final shareStopProvider = ShareStopProvider._();

/// The share just stopped, while its "Sharing stopped" toast offers Undo
/// (DESIGN §5: undo over confirm). Every Stop goes through here.
final class ShareStopProvider extends $NotifierProvider<ShareStop, Share?> {
  /// The share just stopped, while its "Sharing stopped" toast offers Undo
  /// (DESIGN §5: undo over confirm). Every Stop goes through here.
  ShareStopProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareStopProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareStopHash();

  @$internal
  @override
  ShareStop create() => ShareStop();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Share? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Share?>(value),
    );
  }
}

String _$shareStopHash() => r'2ecd56697d218d9839e5eb62907fcbdd74c31424';

/// The share just stopped, while its "Sharing stopped" toast offers Undo
/// (DESIGN §5: undo over confirm). Every Stop goes through here.

abstract class _$ShareStop extends $Notifier<Share?> {
  Share? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Share?, Share?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Share?, Share?>,
              Share?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// A trip share (FR-17) follows the drive: its ETA is kept current, and
/// it stops itself on arrival. The state is the share that ended that way,
/// for the Arrived screen to say so. Kept alive by a listen in the app.

@ProviderFor(TripShare)
final tripShareProvider = TripShareProvider._();

/// A trip share (FR-17) follows the drive: its ETA is kept current, and
/// it stops itself on arrival. The state is the share that ended that way,
/// for the Arrived screen to say so. Kept alive by a listen in the app.
final class TripShareProvider extends $NotifierProvider<TripShare, Share?> {
  /// A trip share (FR-17) follows the drive: its ETA is kept current, and
  /// it stops itself on arrival. The state is the share that ended that way,
  /// for the Arrived screen to say so. Kept alive by a listen in the app.
  TripShareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tripShareProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tripShareHash();

  @$internal
  @override
  TripShare create() => TripShare();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Share? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Share?>(value),
    );
  }
}

String _$tripShareHash() => r'1718b47e8e2090158d5ad5412a1baa73776b9bda';

/// A trip share (FR-17) follows the drive: its ETA is kept current, and
/// it stops itself on arrival. The state is the share that ended that way,
/// for the Arrived screen to say so. Kept alive by a listen in the app.

abstract class _$TripShare extends $Notifier<Share?> {
  Share? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Share?, Share?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Share?, Share?>,
              Share?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
