import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';

/// Your share at `shares/{uid}` (firestore.rules checks the shape and
/// that it ends within 24 hours; a scheduled function deletes it after).
class FirestoreShareRepository implements ShareRepository {
  new(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.doc('shares/$uid');

  @override
  Stream<Share?> watchMine(String uid) => _doc(uid).snapshots().map((s) {
    final d = s.data();
    return d == null ? null : shareFromFirestore(uid, d);
  });

  @override
  Future<void> start(Share share) => _doc(share.ownerId).set({
    'ownerId': share.ownerId,
    'audienceIds': share.audienceIds,
    'mode': share.mode.name,
    'startsAt': FieldValue.serverTimestamp(),
    'expiresAt': Timestamp.fromDate(share.expiresAt),
    'untilStopped': share.untilStopped,
    'destination': ?share.destination,
    'eta': ?switch (share.eta) {
      final eta? => Timestamp.fromDate(eta),
      null => null,
    },
    if (share.endsOnArrival) 'endsOnArrival': true,
  });

  @override
  Future<void> updateEta(String uid, DateTime eta) =>
      _doc(uid).update({'eta': Timestamp.fromDate(eta)});

  /// The position goes in the same write, so nobody sees a last spot
  /// after you stop.
  @override
  Future<void> stop(String uid) =>
      (_db.batch()
            ..delete(_doc(uid))
            ..delete(_db.doc('positions/$uid')))
          .commit();

  @override
  Future<void> extend(String uid, DateTime expiresAt) =>
      _doc(uid).update({'expiresAt': Timestamp.fromDate(expiresAt)});

  @override
  Future<void> setAudience(String uid, List<String> audienceIds) =>
      _doc(uid).update({'audienceIds': audienceIds});
}

/// No Firebase in this build: nothing to share.
class UnavailableShares implements ShareRepository {
  const new();

  @override
  Stream<Share?> watchMine(String uid) => Stream.value(null);

  @override
  Future<void> start(Share share) async {}

  @override
  Future<void> stop(String uid) async {}

  @override
  Future<void> extend(String uid, DateTime expiresAt) async {}

  @override
  Future<void> setAudience(String uid, List<String> audienceIds) async {}

  @override
  Future<void> updateEta(String uid, DateTime eta) async {}
}

Share shareFromFirestore(String ownerId, Map<String, dynamic> d) {
  // startsAt is null in the local echo before the server stamps it.
  final starts = d['startsAt'] as Timestamp?;
  return Share(
    ownerId: ownerId,
    audienceIds: (d['audienceIds'] as List).cast<String>(),
    mode: ShareMode.values.byName(d['mode'] as String),
    startsAt: starts?.toDate() ?? (d['expiresAt'] as Timestamp).toDate(),
    expiresAt: (d['expiresAt'] as Timestamp).toDate(),
    untilStopped: d['untilStopped'] as bool? ?? false,
    destination: d['destination'] as String?,
    eta: (d['eta'] as Timestamp?)?.toDate(),
    endsOnArrival: d['endsOnArrival'] as bool? ?? false,
  );
}
