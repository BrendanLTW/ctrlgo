// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// You, once you can have friends: signed in with a username.

@ProviderFor(me)
final meProvider = MeProvider._();

/// You, once you can have friends: signed in with a username.

final class MeProvider extends $FunctionalProvider<Profile?, Profile?, Profile?>
    with $Provider<Profile?> {
  /// You, once you can have friends: signed in with a username.
  MeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'meProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$meHash();

  @$internal
  @override
  $ProviderElement<Profile?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Profile? create(Ref ref) {
    return me(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Profile? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Profile?>(value),
    );
  }
}

String _$meHash() => r'0d8bf41d0f5a543943482efe099148c5608437c4';

@ProviderFor(friends)
final friendsProvider = FriendsProvider._();

final class FriendsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Friend>>,
          List<Friend>,
          Stream<List<Friend>>
        >
    with $FutureModifier<List<Friend>>, $StreamProvider<List<Friend>> {
  FriendsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'friendsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$friendsHash();

  @$internal
  @override
  $StreamProviderElement<List<Friend>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Friend>> create(Ref ref) {
    return friends(ref);
  }
}

String _$friendsHash() => r'bca2c18a9b7820e1bd6f2d9c889bc82d14fe884f';

@ProviderFor(incomingRequests)
final incomingRequestsProvider = IncomingRequestsProvider._();

final class IncomingRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FriendRequest>>,
          List<FriendRequest>,
          Stream<List<FriendRequest>>
        >
    with
        $FutureModifier<List<FriendRequest>>,
        $StreamProvider<List<FriendRequest>> {
  IncomingRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomingRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomingRequestsHash();

  @$internal
  @override
  $StreamProviderElement<List<FriendRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FriendRequest>> create(Ref ref) {
    return incomingRequests(ref);
  }
}

String _$incomingRequestsHash() => r'3010eb6443922e55b4d88bd0ad8c970a548045a8';

@ProviderFor(outgoingRequests)
final outgoingRequestsProvider = OutgoingRequestsProvider._();

final class OutgoingRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FriendRequest>>,
          List<FriendRequest>,
          Stream<List<FriendRequest>>
        >
    with
        $FutureModifier<List<FriendRequest>>,
        $StreamProvider<List<FriendRequest>> {
  OutgoingRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outgoingRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outgoingRequestsHash();

  @$internal
  @override
  $StreamProviderElement<List<FriendRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FriendRequest>> create(Ref ref) {
    return outgoingRequests(ref);
  }
}

String _$outgoingRequestsHash() => r'ff5d24b72547548b19083d8d62bf501efc73f7d4';
