// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Who's signed in, or null.

@ProviderFor(account)
final accountProvider = AccountProvider._();

/// Who's signed in, or null.

final class AccountProvider
    extends
        $FunctionalProvider<AsyncValue<Account?>, Account?, Stream<Account?>>
    with $FutureModifier<Account?>, $StreamProvider<Account?> {
  /// Who's signed in, or null.
  AccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountHash();

  @$internal
  @override
  $StreamProviderElement<Account?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Account?> create(Ref ref) {
    return account(ref);
  }
}

String _$accountHash() => r'178e29ffb4b9a2630fe3872ceaf21e860781a650';

/// The signed-in user's profile; null when signed out or not yet set up
/// (no username chosen).

@ProviderFor(profile)
final profileProvider = ProfileProvider._();

/// The signed-in user's profile; null when signed out or not yet set up
/// (no username chosen).

final class ProfileProvider
    extends
        $FunctionalProvider<AsyncValue<Profile?>, Profile?, Stream<Profile?>>
    with $FutureModifier<Profile?>, $StreamProvider<Profile?> {
  /// The signed-in user's profile; null when signed out or not yet set up
  /// (no username chosen).
  ProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileHash();

  @$internal
  @override
  $StreamProviderElement<Profile?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Profile?> create(Ref ref) {
    return profile(ref);
  }
}

String _$profileHash() => r'42e4dfbad1a8f01534ac14cbc7718c16427fde04';
