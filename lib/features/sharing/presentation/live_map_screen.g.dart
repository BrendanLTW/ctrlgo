// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_map_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Friends sharing live with you who have a position yet, by name.

@ProviderFor(liveFriends)
final liveFriendsProvider = LiveFriendsProvider._();

/// Friends sharing live with you who have a position yet, by name.

final class LiveFriendsProvider
    extends
        $FunctionalProvider<
          List<LiveFriend>,
          List<LiveFriend>,
          List<LiveFriend>
        >
    with $Provider<List<LiveFriend>> {
  /// Friends sharing live with you who have a position yet, by name.
  LiveFriendsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveFriendsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveFriendsHash();

  @$internal
  @override
  $ProviderElement<List<LiveFriend>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<LiveFriend> create(Ref ref) {
    return liveFriends(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<LiveFriend> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<LiveFriend>>(value),
    );
  }
}

String _$liveFriendsHash() => r'23fc974ea8a1d65d67ec81afbd26c532aaa1ca5c';

/// One painted pin per look, cached.

@ProviderFor(friendPinIcon)
final friendPinIconProvider = FriendPinIconFamily._();

/// One painted pin per look, cached.

final class FriendPinIconProvider
    extends
        $FunctionalProvider<
          AsyncValue<PaintedPin>,
          PaintedPin,
          FutureOr<PaintedPin>
        >
    with $FutureModifier<PaintedPin>, $FutureProvider<PaintedPin> {
  /// One painted pin per look, cached.
  FriendPinIconProvider._({
    required FriendPinIconFamily super.from,
    required ({
      String uid,
      String initial,
      bool stale,
      String? label,
      Brightness brightness,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'friendPinIconProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$friendPinIconHash();

  @override
  String toString() {
    return r'friendPinIconProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<PaintedPin> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PaintedPin> create(Ref ref) {
    final argument =
        this.argument
            as ({
              String uid,
              String initial,
              bool stale,
              String? label,
              Brightness brightness,
            });
    return friendPinIcon(
      ref,
      uid: argument.uid,
      initial: argument.initial,
      stale: argument.stale,
      label: argument.label,
      brightness: argument.brightness,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FriendPinIconProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$friendPinIconHash() => r'69536d036675d8eb6baa0a9de96ee97ab2760eb0';

/// One painted pin per look, cached.

final class FriendPinIconFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<PaintedPin>,
          ({
            String uid,
            String initial,
            bool stale,
            String? label,
            Brightness brightness,
          })
        > {
  FriendPinIconFamily._()
    : super(
        retry: null,
        name: r'friendPinIconProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// One painted pin per look, cached.

  FriendPinIconProvider call({
    required String uid,
    required String initial,
    required bool stale,
    required String? label,
    required Brightness brightness,
  }) => FriendPinIconProvider._(
    argument: (
      uid: uid,
      initial: initial,
      stale: stale,
      label: label,
      brightness: brightness,
    ),
    from: this,
  );

  @override
  String toString() => r'friendPinIconProvider';
}

/// Drive time from you to a friend's position. Callers round the spot, so
/// a friend creeping along doesn't cost a route call every update.

@ProviderFor(driveTimeTo)
final driveTimeToProvider = DriveTimeToFamily._();

/// Drive time from you to a friend's position. Callers round the spot, so
/// a friend creeping along doesn't cost a route call every update.

final class DriveTimeToProvider
    extends
        $FunctionalProvider<
          AsyncValue<Duration?>,
          Duration?,
          FutureOr<Duration?>
        >
    with $FutureModifier<Duration?>, $FutureProvider<Duration?> {
  /// Drive time from you to a friend's position. Callers round the spot, so
  /// a friend creeping along doesn't cost a route call every update.
  DriveTimeToProvider._({
    required DriveTimeToFamily super.from,
    required (double, double) super.argument,
  }) : super(
         retry: null,
         name: r'driveTimeToProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$driveTimeToHash();

  @override
  String toString() {
    return r'driveTimeToProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Duration?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Duration?> create(Ref ref) {
    final argument = this.argument as (double, double);
    return driveTimeTo(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is DriveTimeToProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$driveTimeToHash() => r'7005b01e486f105af31162ac181db050e35ef85f';

/// Drive time from you to a friend's position. Callers round the spot, so
/// a friend creeping along doesn't cost a route call every update.

final class DriveTimeToFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Duration?>, (double, double)> {
  DriveTimeToFamily._()
    : super(
        retry: null,
        name: r'driveTimeToProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Drive time from you to a friend's position. Callers round the spot, so
  /// a friend creeping along doesn't cost a route call every update.

  DriveTimeToProvider call(double lat, double lng) =>
      DriveTimeToProvider._(argument: (lat, lng), from: this);

  @override
  String toString() => r'driveTimeToProvider';
}
