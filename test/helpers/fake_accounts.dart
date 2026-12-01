import 'dart:async';

import 'package:ctrlgo/features/auth/domain/account.dart';

/// Signs in instantly as whoever [nextSignIn] says.
class FakeAuth implements AuthRepository {
  new({Account? signedIn, this.nextSignIn = const Account(uid: 'aisyah')})
    : _current = signedIn;

  Account? _current;
  final Account nextSignIn;
  final _changes = StreamController<Account?>.broadcast();

  @override
  bool available = true;

  @override
  bool get canSignInForTesting => false;

  @override
  Stream<Account?> watch() async* {
    yield _current;
    yield* _changes.stream;
  }

  void _set(Account? a) => _changes.add(_current = a);

  @override
  Future<void> signInWithGoogle() async => _set(nextSignIn);

  @override
  Future<void> signInWithApple() async => _set(nextSignIn);

  @override
  Future<void> signInForTesting(String name) async => _set(nextSignIn);

  @override
  Future<void> signOut() async => _set(null);
}

/// Profiles and taken names in memory, with the same lock as the rules.
class FakeProfiles implements ProfileRepository {
  new([Iterable<Profile> profiles = const []]) {
    for (final p in profiles) {
      _byUid[p.uid] = p;
      taken.add(p.username);
    }
  }

  final _byUid = <String, Profile>{};
  final taken = <String>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Profile?> watch(String uid) async* {
    yield _byUid[uid];
    await for (final _ in _changes.stream) {
      yield _byUid[uid];
    }
  }

  @override
  Future<bool> isFree(String username) async => !taken.contains(username);

  @override
  Future<void> claim({
    required String uid,
    required String displayName,
    required String username,
  }) async {
    if (!taken.add(username)) throw UsernameTaken(username);
    _byUid[uid] = Profile(
      uid: uid,
      displayName: displayName,
      username: username,
    );
    _changes.add(null);
  }
}
