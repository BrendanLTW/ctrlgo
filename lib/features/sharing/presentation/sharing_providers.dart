import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/sharing/domain/live_position.dart';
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

/// Publishes your position while you share live (3.5): background fixes,
/// Balanced throttle. True while publishing. Kept alive by a listen in
/// the app widget, so it runs on any screen.
@Riverpod(keepAlive: true)
bool locationPublisher(Ref ref) {
  final share = ref.watch(activeShareProvider);
  if (share == null || share.mode != ShareMode.live) return false;
  final repo = ref.watch(livePositionRepositoryProvider);
  final battery = ref.watch(batteryLevelProvider);
  final throttle = PublishThrottle();
  Future<void> publish(GeoPosition fix) async => await repo.publish(
    LivePosition(
      ownerId: share.ownerId,
      lat: fix.lat,
      lng: fix.lng,
      accuracyM: fix.accuracyM,
      headingDeg: fix.headingDeg,
      speedKmh: fix.speedKmh,
      battery: await battery.percent(),
      updatedAt: fix.timestamp,
    ),
  );
  final sub = ref.watch(sharingPositionSourceProvider).positions.listen((fix) {
    if (throttle.offer(fix)) unawaited(publish(fix));
  }, onError: (Object _) {});
  ref.onDispose(sub.cancel);
  return true;
}

/// The time, once a minute, so ages ("Updated 12 min ago") and staleness
/// move on their own.
@riverpod
Stream<DateTime> minuteTick(Ref ref) async* {
  final clock = ref.watch(clockProvider);
  yield clock.now();
  yield* Stream.periodic(const Duration(minutes: 1), (_) => clock.now());
}

/// Friends' running shares that include you, by owner.
@riverpod
Map<String, Share> sharesWithMe(Ref ref) {
  final me = ref.watch(meProvider);
  if (me == null) return const {};
  final shares = ref.watch(_sharesIncludingProvider(me.uid)).value ?? const [];
  final now =
      ref.watch(minuteTickProvider).value ?? ref.watch(clockProvider).now();
  return {
    for (final s in shares)
      if (s.isActiveAt(now)) s.ownerId: s,
  };
}

@riverpod
Stream<List<Share>> _sharesIncluding(Ref ref, String me) =>
    ref.watch(livePositionRepositoryProvider).watchSharesWith(me);

/// Where [ownerId] is, while they share live with you.
@riverpod
Stream<LivePosition?> friendPosition(Ref ref, String ownerId) =>
    ref.watch(livePositionRepositoryProvider).watch(ownerId);
