import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sharing_providers.g.dart';

/// Your share as stored, which may have ended moments ago.
@riverpod
Stream<Share?> myShare(Ref ref) {
  final me = ref.watch(meProvider);
  if (me == null) return Stream.value(null);
  return ref.watch(shareRepositoryProvider).watchMine(me.uid);
}

/// Your share while it's running: null once it ends, even before the
/// server deletes it. Re-checks at the expiry time.
@riverpod
Share? activeShare(Ref ref) {
  final share = ref.watch(myShareProvider).value;
  if (share == null) return null;
  final now = ref.watch(clockProvider).now();
  if (!share.isActiveAt(now)) return null;
  final timer = Timer(share.expiresAt.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return share;
}
