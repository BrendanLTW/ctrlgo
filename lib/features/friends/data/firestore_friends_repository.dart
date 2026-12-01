import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';

/// Friends in Firestore: `friendRequests/{from}_{to}`,
/// `friendships/{pairId}` and `blocks/{blocker}_{blocked}`, shaped to pass
/// firestore.rules.
class FirestoreFriendsRepository implements FriendsRepository {
  new(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('friendRequests');

  Future<Profile?> _profile(String uid) async {
    try {
      final d = (await _db.doc('users/$uid').get()).data();
      if (d == null) return null;
      return Profile(
        uid: uid,
        displayName: d['displayName'] as String? ?? '',
        username: d['username'] as String? ?? '',
      );
    } on FirebaseException catch (e) {
      // They blocked you: as if they didn't exist.
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  /// Profiles for [uids], skipping any you can't see.
  Future<Map<String, Profile>> _profiles(Iterable<String> uids) async {
    final all = await Future.wait(uids.toSet().map(_profile));
    return {for (final p in all.nonNulls) p.uid: p};
  }

  @override
  Stream<List<Friend>> watchFriends(String me) => _db
      .collection('friendships')
      .where('userIds', arrayContains: me)
      .snapshots()
      .asyncMap((snap) async {
        final other = {
          for (final d in snap.docs)
            (d['userIds'] as List).cast<String>().firstWhere((u) => u != me):
                (d['createdAt'] as Timestamp?)?.toDate(),
        };
        final profiles = await _profiles(other.keys);
        return [
          for (final MapEntry(:key, :value) in other.entries)
            if (profiles[key] case final p?) Friend(profile: p, since: value),
        ]..sort(
          (a, b) => a.profile.displayName.toLowerCase().compareTo(
            b.profile.displayName.toLowerCase(),
          ),
        );
      });

  Stream<List<FriendRequest>> _watch(String field, String me) => _requests
      .where(field, isEqualTo: me)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .asyncMap((snap) async {
        final ids = [
          for (final d in snap.docs)
            (d['fromId'] as String, d['toId'] as String),
        ];
        final profiles = await _profiles(ids.expand((p) => [p.$1, p.$2]));
        return [
          for (final (from, to) in ids)
            if ((profiles[from], profiles[to]) case (final f?, final t?))
              FriendRequest(from: f, to: t),
        ];
      });

  @override
  Stream<List<FriendRequest>> watchIncoming(String me) => _watch('toId', me);

  @override
  Stream<List<FriendRequest>> watchOutgoing(String me) => _watch('fromId', me);

  @override
  Future<Profile?> findByUsername(String username) async {
    try {
      final uid = (await _db.doc('usernames/$username').get()).data()?['uid'];
      return uid is String ? await _profile(uid) : null;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<Relation> relation(String me, String other) async {
    final (friends, mine, theirs) = await (
      _db.doc('friendships/${pairId(me, other)}').get(),
      _requests.doc('${me}_$other').get(),
      _requests.doc('${other}_$me').get(),
    ).wait;
    if (friends.exists) return Relation.friends;
    if (theirs.data()?['status'] == 'pending') return Relation.theyAsked;
    return switch (mine.data()?['status']) {
      'pending' => Relation.requested,
      'declined' => Relation.declined,
      _ => Relation.none,
    };
  }

  @override
  Future<void> request(String me, String other) =>
      _requests.doc('${me}_$other').set({
        'fromId': me,
        'toId': other,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> cancel(String me, String other) =>
      _requests.doc('${me}_$other').delete();

  /// The request goes and the friendship comes in one write; the rules
  /// only allow the friendship alongside that deletion.
  @override
  Future<void> accept(String me, String from) =>
      (_db.batch()
            ..delete(_requests.doc('${from}_$me'))
            ..set(_db.doc('friendships/${pairId(me, from)}'), {
              'userIds': [from, me],
              'createdAt': FieldValue.serverTimestamp(),
            }))
          .commit();

  @override
  Future<void> decline(String me, String from) =>
      _requests.doc('${from}_$me').update({'status': 'declined'});

  @override
  Future<void> remove(String me, String friend) =>
      _db.doc('friendships/${pairId(me, friend)}').delete();

  @override
  Future<void> block(String me, String other) async {
    // Only what exists and we may delete: the rules refuse deleting a
    // missing document, and a batch fails whole.
    final (friendship, mine, theirs, share) = await (
      _db.doc('friendships/${pairId(me, other)}').get(),
      _requests.doc('${me}_$other').get(),
      _requests.doc('${other}_$me').get(),
      _db.doc('shares/$me').get(),
    ).wait;
    final batch = _db.batch()
      ..set(_db.doc('blocks/${me}_$other'), {
        'blockerId': me,
        'blockedId': other,
        'createdAt': FieldValue.serverTimestamp(),
      });
    if (friendship.exists) batch.delete(friendship.reference);
    if (mine.data()?['status'] == 'pending') batch.delete(mine.reference);
    if (theirs.exists) batch.delete(theirs.reference);
    // Out of your share too; a share needs someone, so it ends if they
    // were the only one.
    final audience = (share.data()?['audienceIds'] as List?)?.cast<String>();
    if (audience != null && audience.contains(other)) {
      if (audience.length == 1) {
        batch
          ..delete(share.reference)
          ..delete(_db.doc('positions/$me'));
      } else {
        batch.update(share.reference, {
          'audienceIds': FieldValue.arrayRemove([other]),
        });
      }
    }
    await batch.commit();
  }
}

/// No Firebase in this build: no friends.
class UnavailableFriends implements FriendsRepository {
  const new();

  @override
  Stream<List<Friend>> watchFriends(String me) => Stream.value(const []);

  @override
  Stream<List<FriendRequest>> watchIncoming(String me) =>
      Stream.value(const []);

  @override
  Stream<List<FriendRequest>> watchOutgoing(String me) =>
      Stream.value(const []);

  @override
  Future<Profile?> findByUsername(String username) async => null;

  @override
  Future<Relation> relation(String me, String other) async => Relation.none;

  @override
  Future<void> request(String me, String other) async {}

  @override
  Future<void> cancel(String me, String other) async {}

  @override
  Future<void> accept(String me, String from) async {}

  @override
  Future<void> decline(String me, String from) async {}

  @override
  Future<void> remove(String me, String friend) async {}

  @override
  Future<void> block(String me, String other) async {}
}
