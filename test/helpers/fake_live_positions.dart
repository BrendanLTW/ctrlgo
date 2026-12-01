import 'dart:async';

import 'package:ctrlgo/features/sharing/domain/live_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';

/// Positions and shares-with-me in memory.
class FakeLivePositions implements LivePositionRepository {
  new({
    Iterable<Share> sharesWithMe = const [],
    Iterable<LivePosition> at = const [],
  }) : sharesWithMe = [...sharesWithMe] {
    for (final p in at) {
      positions[p.ownerId] = p;
    }
  }

  final List<Share> sharesWithMe;
  final positions = <String, LivePosition>{};

  /// Everything published, in order.
  final published = <LivePosition>[];
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Future<void> publish(LivePosition position) async {
    published.add(position);
    positions[position.ownerId] = position;
    _changes.add(null);
  }

  @override
  Future<void> clear(String uid) async {
    positions.remove(uid);
    _changes.add(null);
  }

  @override
  Stream<List<Share>> watchSharesWith(String me) => _watch(
    () => [
      for (final s in sharesWithMe)
        if (s.audienceIds.contains(me)) s,
    ],
  );

  @override
  Stream<LivePosition?> watch(String ownerId) =>
      _watch(() => positions[ownerId]);
}
