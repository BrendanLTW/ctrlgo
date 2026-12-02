import 'dart:async';

import 'package:ctrlgo/features/sharing/domain/share.dart';

/// Shares in memory, one per owner.
class FakeShares implements ShareRepository {
  new([Iterable<Share> shares = const []]) {
    for (final s in shares) {
      byOwner[s.ownerId] = s;
    }
  }

  final byOwner = <String, Share>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Share?> watchMine(String uid) async* {
    yield byOwner[uid];
    await for (final _ in _changes.stream) {
      yield byOwner[uid];
    }
  }

  @override
  Future<void> start(Share share) async {
    byOwner[share.ownerId] = share;
    _changes.add(null);
  }

  @override
  Future<void> stop(String uid) async {
    byOwner.remove(uid);
    _changes.add(null);
  }

  final etaUpdates = <DateTime>[];

  @override
  Future<void> updateEta(String uid, DateTime eta) async {
    etaUpdates.add(eta);
    byOwner[uid] = byOwner[uid]!.copyWith(eta: eta);
    _changes.add(null);
  }

  @override
  Future<void> setAudience(String uid, List<String> audienceIds) async {
    byOwner[uid] = byOwner[uid]!.copyWith(audienceIds: audienceIds);
    _changes.add(null);
  }

  @override
  Future<void> extend(String uid, DateTime expiresAt) async {
    byOwner[uid] = byOwner[uid]!.copyWith(expiresAt: expiresAt);
    _changes.add(null);
  }
}
