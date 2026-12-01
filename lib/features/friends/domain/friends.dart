import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'friends.freezed.dart';

/// A friend: their profile and when you became friends (PRD §7 Friendship).
@freezed
abstract class Friend with _$Friend {
  const factory({required Profile profile, DateTime? since}) = _Friend;
}

/// Someone asking to be your friend, or you asking them.
@freezed
abstract class FriendRequest with _$FriendRequest {
  const factory({required Profile from, required Profile to}) = _FriendRequest;
}

/// What you see of another user when deciding whether to add them.
enum Relation { none, friends, requested, theyAsked, declined }

abstract interface class FriendsRepository {
  Stream<List<Friend>> watchFriends(String me);

  /// Pending requests to [me].
  Stream<List<FriendRequest>> watchIncoming(String me);

  /// Pending requests from [me].
  Stream<List<FriendRequest>> watchOutgoing(String me);

  /// The profile behind [username], or null if there's none you may see
  /// (unknown, or they blocked you).
  Future<Profile?> findByUsername(String username);

  Future<Relation> relation(String me, String other);

  Future<void> request(String me, String other);
  Future<void> cancel(String me, String other);
  Future<void> accept(String me, String from);
  Future<void> decline(String me, String from);
  Future<void> remove(String me, String friend);

  /// Blocks [other] and ends anything between you: friendship and requests
  /// either way. They aren't told.
  Future<void> block(String me, String other);
}

/// A friendship's id: both uids sorted, as `pairId` in firestore.rules.
String pairId(String a, String b) => a.compareTo(b) < 0 ? '${a}_$b' : '${b}_$a';

/// The invite link and QR payload for [username].
Uri inviteLink(String username) => Uri.https('ctrlgo.app', '/u/$username');

/// The username in an invite link or scanned code, or null if it isn't one.
String? usernameFromInvite(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || uri.host != 'ctrlgo.app') return null;
  final s = uri.pathSegments;
  if (s.length != 2 || s.first != 'u' || s.last.isEmpty) return null;
  return s.last;
}
