import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ctrlgo/features/sharing/data/firestore_share_repository.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';

/// Positions at `positions/{uid}`; firestore.rules allows writing one only
/// while sharing live, and reading it only for that share's audience.
class FirestoreLivePositionRepository implements LivePositionRepository {
  new(this._db);

  final FirebaseFirestore _db;

  @override
  Future<void> publish(LivePosition p) =>
      _db.doc('positions/${p.ownerId}').set({
        'lat': p.lat,
        'lng': p.lng,
        'accuracyM': p.accuracyM,
        'headingDeg': ?p.headingDeg,
        'speedKmh': ?p.speedKmh,
        'battery': ?p.battery,
        // The server's time, so a phone clock can't make it look fresher.
        'updatedAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> clear(String uid) => _db.doc('positions/$uid').delete();

  @override
  Stream<List<Share>> watchSharesWith(String me) => _db
      .collection('shares')
      .where('audienceIds', arrayContains: me)
      .snapshots()
      .map((s) => [for (final d in s.docs) shareFromFirestore(d.id, d.data())]);

  @override
  Stream<LivePosition?> watch(String ownerId) => _db
      .doc('positions/$ownerId')
      .snapshots()
      .map((s) {
        final d = s.data();
        // updatedAt is null in the local echo before the server stamps it.
        final updated = d?['updatedAt'] as Timestamp?;
        if (d == null || updated == null) return null;
        return LivePosition(
          ownerId: ownerId,
          lat: (d['lat'] as num).toDouble(),
          lng: (d['lng'] as num).toDouble(),
          accuracyM: (d['accuracyM'] as num).toDouble(),
          headingDeg: (d['headingDeg'] as num?)?.toDouble(),
          speedKmh: (d['speedKmh'] as num?)?.toDouble(),
          battery: (d['battery'] as num?)?.toInt(),
          updatedAt: updated.toDate(),
        );
      })
      // Denied once the share ends: as if they stopped sharing.
      .handleError(
        (Object e) {},
        test: (e) => e is FirebaseException && e.code == 'permission-denied',
      );
}

/// No Firebase in this build: nobody shares.
class UnavailableLivePositions implements LivePositionRepository {
  const new();

  @override
  Future<void> publish(LivePosition position) async {}

  @override
  Future<void> clear(String uid) async {}

  @override
  Stream<List<Share>> watchSharesWith(String me) => Stream.value(const []);

  @override
  Stream<LivePosition?> watch(String ownerId) => Stream.value(null);
}
