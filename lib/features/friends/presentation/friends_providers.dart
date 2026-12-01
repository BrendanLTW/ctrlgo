import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/auth/presentation/account_providers.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'friends_providers.g.dart';

/// You, once you can have friends: signed in with a username.
@riverpod
Profile? me(Ref ref) => ref.watch(profileProvider).value;

@riverpod
Stream<List<Friend>> friends(Ref ref) {
  final me = ref.watch(meProvider);
  if (me == null) return Stream.value(const []);
  return ref.watch(friendsRepositoryProvider).watchFriends(me.uid);
}

@riverpod
Stream<List<FriendRequest>> incomingRequests(Ref ref) {
  final me = ref.watch(meProvider);
  if (me == null) return Stream.value(const []);
  return ref.watch(friendsRepositoryProvider).watchIncoming(me.uid);
}

@riverpod
Stream<List<FriendRequest>> outgoingRequests(Ref ref) {
  final me = ref.watch(meProvider);
  if (me == null) return Stream.value(const []);
  return ref.watch(friendsRepositoryProvider).watchOutgoing(me.uid);
}
