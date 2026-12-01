import 'package:freezed_annotation/freezed_annotation.dart';

part 'account.freezed.dart';

/// Who's signed in, from the identity provider.
@freezed
abstract class Account with _$Account {
  const factory({required String uid, @Default('') String displayName}) =
      _Account;
}

/// A user's public profile (PRD §7 User).
@freezed
abstract class Profile with _$Profile {
  const factory({
    required String uid,
    required String displayName,
    required String username,
  }) = _Profile;
}

abstract interface class AuthRepository {
  /// False when this build has no Firebase project: account features say
  /// so instead of failing.
  bool get available;

  /// Only against the emulators: sign in without Google or Apple.
  bool get canSignInForTesting;

  Stream<Account?> watch();

  Future<void> signInWithGoogle();
  Future<void> signInWithApple();
  Future<void> signInForTesting(String name);
  Future<void> signOut();
}

/// The name someone else already has.
class UsernameTaken implements Exception {
  const new(this.username);
  final String username;
}

abstract interface class ProfileRepository {
  Stream<Profile?> watch(String uid);

  Future<bool> isFree(String username);

  /// Creates your profile with [username], reserving the name in the same
  /// transaction. Throws [UsernameTaken] if it's gone.
  Future<void> claim({
    required String uid,
    required String displayName,
    required String username,
  });
}
