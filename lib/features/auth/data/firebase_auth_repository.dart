import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Auth with Google and Apple (FR-06), through firebase_auth's own
/// provider flows, so no extra sign-in packages are needed.
class FirebaseAuthRepository implements AuthRepository {
  new(this._auth, {required this.canSignInForTesting});

  final FirebaseAuth _auth;

  @override
  final bool canSignInForTesting;

  @override
  bool get available => true;

  @override
  Stream<Account?> watch() => _auth.authStateChanges().map(
    (u) => u == null
        ? null
        : Account(uid: u.uid, displayName: u.displayName ?? ''),
  );

  @override
  Future<void> signInWithGoogle() =>
      _auth.signInWithProvider(GoogleAuthProvider());

  @override
  Future<void> signInWithApple() =>
      _auth.signInWithProvider(AppleAuthProvider());

  /// The Auth emulator accepts any email and password; the name makes the
  /// account recognisable when testing friends.
  @override
  Future<void> signInForTesting(String name) async {
    final email = '${name.toLowerCase().replaceAll(' ', '.')}@test.ctrlgo';
    final UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: 'test-password',
      );
    } on FirebaseAuthException {
      final created = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: 'test-password',
      );
      await created.user?.updateDisplayName(name);
      return;
    }
    if ((cred.user?.displayName ?? '').isEmpty) {
      await cred.user?.updateDisplayName(name);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

/// This build has no Firebase project: nobody can sign in.
class UnavailableAuth implements AuthRepository {
  const new();

  @override
  bool get available => false;

  @override
  bool get canSignInForTesting => false;

  @override
  Stream<Account?> watch() => Stream.value(null);

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signInWithApple() async {}

  @override
  Future<void> signInForTesting(String name) async {}

  @override
  Future<void> signOut() async {}
}

/// Profiles in `users/{uid}`, names locked in `usernames/{name}`
/// (firestore.rules enforces both).
class FirestoreProfileRepository implements ProfileRepository {
  new(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<Profile?> watch(String uid) =>
      _db.doc('users/$uid').snapshots().map((s) {
        final d = s.data();
        if (d == null) return null;
        return Profile(
          uid: uid,
          displayName: d['displayName'] as String? ?? '',
          username: d['username'] as String? ?? '',
        );
      });

  @override
  Future<bool> isFree(String username) async =>
      !(await _db.doc('usernames/$username').get()).exists;

  /// A transaction (PLAN 3.2): if the name is taken between the check and
  /// the write, Firestore retries, sees it taken, and we say so.
  @override
  Future<void> claim({
    required String uid,
    required String displayName,
    required String username,
  }) => _db.runTransaction((tx) async {
    final name = _db.doc('usernames/$username');
    if ((await tx.get(name)).exists) throw UsernameTaken(username);
    tx
      ..set(_db.doc('users/$uid'), {
        'displayName': displayName,
        'username': username,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(name, {'uid': uid});
  });
}

/// No Firebase: no profiles.
class UnavailableProfiles implements ProfileRepository {
  const new();

  @override
  Stream<Profile?> watch(String uid) => Stream.value(null);

  @override
  Future<bool> isFree(String username) async => false;

  @override
  Future<void> claim({
    required String uid,
    required String displayName,
    required String username,
  }) async {}
}
