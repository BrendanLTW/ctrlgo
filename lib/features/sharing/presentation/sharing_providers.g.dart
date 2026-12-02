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

/// Publishes your position while you share live (3.5): background fixes,
/// Balanced throttle. True while publishing. Kept alive by a listen in
/// the app widget, so it runs on any screen.

@ProviderFor(locationPublisher)
final locationPublisherProvider = LocationPublisherProvider._();

/// Publishes your position while you share live (3.5): background fixes,
/// Balanced throttle. True while publishing. Kept alive by a listen in
/// the app widget, so it runs on any screen.

final class LocationPublisherProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Publishes your position while you share live (3.5): background fixes,
  /// Balanced throttle. True while publishing. Kept alive by a listen in
  /// the app widget, so it runs on any screen.
  LocationPublisherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationPublisherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationPublisherHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return locationPublisher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$locationPublisherHash() => r'0df0a5c11eaec289cc9739bbcbcc319c25f495f5';

/// The time, once a minute, so ages ("Updated 12 min ago") and staleness
/// move on their own.

@ProviderFor(minuteTick)
final minuteTickProvider = MinuteTickProvider._();

/// The time, once a minute, so ages ("Updated 12 min ago") and staleness
/// move on their own.

final class MinuteTickProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime>, DateTime, Stream<DateTime>>
    with $FutureModifier<DateTime>, $StreamProvider<DateTime> {
  /// The time, once a minute, so ages ("Updated 12 min ago") and staleness
  /// move on their own.
  MinuteTickProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'minuteTickProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$minuteTickHash();

  @$internal
  @override
  $StreamProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime> create(Ref ref) {
    return minuteTick(ref);
  }
}

String _$minuteTickHash() => r'35d540f44c06994d02ee4f7d444f5eb97956b766';

/// Friends' running shares that include you, by owner.

@ProviderFor(sharesWithMe)
final sharesWithMeProvider = SharesWithMeProvider._();

/// Friends' running shares that include you, by owner.

final class SharesWithMeProvider
    extends
        $FunctionalProvider<
          Map<String, Share>,
          Map<String, Share>,
          Map<String, Share>
        >
    with $Provider<Map<String, Share>> {
  /// Friends' running shares that include you, by owner.
  SharesWithMeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharesWithMeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharesWithMeHash();

  @$internal
  @override
  $ProviderElement<Map<String, Share>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, Share> create(Ref ref) {
    return sharesWithMe(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, Share> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, Share>>(value),
    );
  }
}

String _$sharesWithMeHash() => r'ff40183d94c544eea898958ccf51b3e793308960';

@ProviderFor(_sharesIncluding)
final _sharesIncludingProvider = _SharesIncludingFamily._();

final class _SharesIncludingProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Share>>,
          List<Share>,
          Stream<List<Share>>
        >
    with $FutureModifier<List<Share>>, $StreamProvider<List<Share>> {
  _SharesIncludingProvider._({
    required _SharesIncludingFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_sharesIncludingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_sharesIncludingHash();

  @override
  String toString() {
    return r'_sharesIncludingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Share>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Share>> create(Ref ref) {
    final argument = this.argument as String;
    return _sharesIncluding(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _SharesIncludingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_sharesIncludingHash() => r'030ea1e4010101f116b8f1f81c8b90068828516e';

final class _SharesIncludingFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Share>>, String> {
  _SharesIncludingFamily._()
    : super(
        retry: null,
        name: r'_sharesIncludingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _SharesIncludingProvider call(String me) =>
      _SharesIncludingProvider._(argument: me, from: this);

  @override
  String toString() => r'_sharesIncludingProvider';
}

/// Where [ownerId] is, while they share live with you.

@ProviderFor(friendPosition)
final friendPositionProvider = FriendPositionFamily._();

/// Where [ownerId] is, while they share live with you.

final class FriendPositionProvider
    extends
        $FunctionalProvider<
          AsyncValue<LivePosition?>,
          LivePosition?,
          Stream<LivePosition?>
        >
    with $FutureModifier<LivePosition?>, $StreamProvider<LivePosition?> {
  /// Where [ownerId] is, while they share live with you.
  FriendPositionProvider._({
    required FriendPositionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'friendPositionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$friendPositionHash();

  @override
  String toString() {
    return r'friendPositionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<LivePosition?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LivePosition?> create(Ref ref) {
    final argument = this.argument as String;
    return friendPosition(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FriendPositionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$friendPositionHash() => r'cfc3b46274340793dd70e292a714487572667dd1';

/// Where [ownerId] is, while they share live with you.

final class FriendPositionFamily extends $Family
    with $FunctionalFamilyOverride<Stream<LivePosition?>, String> {
  FriendPositionFamily._()
    : super(
        retry: null,
        name: r'friendPositionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Where [ownerId] is, while they share live with you.

  FriendPositionProvider call(String ownerId) =>
      FriendPositionProvider._(argument: ownerId, from: this);

  @override
  String toString() => r'friendPositionProvider';
}
