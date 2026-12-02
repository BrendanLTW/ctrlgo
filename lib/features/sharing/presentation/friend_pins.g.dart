// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend_pins.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Paints friend pins. A provider so tests can swap in plain markers:
/// painting real ones needs real async.

@ProviderFor(friendPinPainter)
final friendPinPainterProvider = FriendPinPainterProvider._();

/// Paints friend pins. A provider so tests can swap in plain markers:
/// painting real ones needs real async.

final class FriendPinPainterProvider
    extends
        $FunctionalProvider<
          FriendPinPainter,
          FriendPinPainter,
          FriendPinPainter
        >
    with $Provider<FriendPinPainter> {
  /// Paints friend pins. A provider so tests can swap in plain markers:
  /// painting real ones needs real async.
  FriendPinPainterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'friendPinPainterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$friendPinPainterHash();

  @$internal
  @override
  $ProviderElement<FriendPinPainter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FriendPinPainter create(Ref ref) {
    return friendPinPainter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FriendPinPainter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FriendPinPainter>(value),
    );
  }
}

String _$friendPinPainterHash() => r'7d938387d689abe1adce7c59c87078d9976ead60';
