import 'dart:async';

import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';

/// Friends in memory, following the same rules as firestore.rules: one
/// request per pair, accept only what was sent to you, blocking hides.
class FakeFriends implements FriendsRepository {
  new(Iterable<Profile> people) {
    for (final p in people) {
      _people[p.uid] = p;
    }
  }

  final _people = <String, Profile>{};

  /// `from_to` → status.
  final requests = <String, String>{};
  final friendships = <String>{};
  final blocks = <String>{};
  final _changes = StreamController<void>.broadcast();

  void _changed() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  List<FriendRequest> _pending(bool Function(String from, String to) keep) => [
    for (final MapEntry(:key, :value) in requests.entries)
      if (value == 'pending')
        if (key.split('_') case [final from, final to] when keep(from, to))
          FriendRequest(from: _people[from]!, to: _people[to]!),
  ];

  @override
  Stream<List<Friend>> watchFriends(String me) => _watch(
    () => [
      for (final id in friendships)
        if (id.split('_') case final ids when ids.contains(me))
          Friend(
            profile: _people[ids.firstWhere((u) => u != me)]!,
            since: DateTime.utc(2025, 3),
          ),
      // By name, as the real repository returns them.
    ]..sort((a, b) => a.profile.displayName.compareTo(b.profile.displayName)),
  );

  @override
  Stream<List<FriendRequest>> watchIncoming(String me) =>
      _watch(() => _pending((_, to) => to == me));

  @override
  Stream<List<FriendRequest>> watchOutgoing(String me) =>
      _watch(() => _pending((from, _) => from == me));

  /// Without a "me", the fake can't hide blockers; tests use [relation].
  @override
  Future<Profile?> findByUsername(String username) async =>
      _people.values.where((p) => p.username == username).firstOrNull;

  @override
  Future<Relation> relation(String me, String other) async {
    if (friendships.contains(pairId(me, other))) return Relation.friends;
    if (requests['${other}_$me'] == 'pending') return Relation.theyAsked;
    return switch (requests['${me}_$other']) {
      'pending' => Relation.requested,
      'declined' => Relation.declined,
      _ => Relation.none,
    };
  }

  @override
  Future<void> request(String me, String other) async {
    if (blocks.contains('${other}_$me') || blocks.contains('${me}_$other')) {
      throw StateError('blocked');
    }
    requests.putIfAbsent('${me}_$other', () => 'pending');
    _changed();
  }

  @override
  Future<void> cancel(String me, String other) async {
    requests.remove('${me}_$other');
    _changed();
  }

  @override
  Future<void> accept(String me, String from) async {
    if (requests.remove('${from}_$me') != 'pending') throw StateError('none');
    friendships.add(pairId(me, from));
    _changed();
  }

  @override
  Future<void> decline(String me, String from) async {
    requests['${from}_$me'] = 'declined';
    _changed();
  }

  @override
  Future<void> remove(String me, String friend) async {
    friendships.remove(pairId(me, friend));
    _changed();
  }

  @override
  Future<void> block(String me, String other) async {
    blocks.add('${me}_$other');
    friendships.remove(pairId(me, other));
    requests
      ..remove('${other}_$me')
      ..removeWhere((k, v) => k == '${me}_$other' && v == 'pending');
    _changed();
  }
}
