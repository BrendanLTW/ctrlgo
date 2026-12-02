import 'package:freezed_annotation/freezed_annotation.dart';

part 'share.freezed.dart';

/// What the audience sees (PRD US-10).
enum ShareMode { live, eta }

/// The ShareSheet's durations. Every share ends on the server: "Always"
/// is 24 hours you can renew (decided 2026-12-01).
enum ShareDuration { minutes15, hour1, today, always }

/// How long "Always" lasts before it needs renewing.
const alwaysWindow = Duration(hours: 24);

/// Your location shared with chosen friends until [expiresAt] (PRD §7
/// Share). One per owner: a new share replaces the old.
@freezed
abstract class Share with _$Share {
  const factory({
    required String ownerId,
    required List<String> audienceIds,
    required ShareMode mode,
    required DateTime startsAt,
    required DateTime expiresAt,

    /// Started as "Always": offer to keep it going.
    @Default(false) bool untilStopped,
  }) = _Share;

  const new _();

  bool isActiveAt(DateTime now) => now.isBefore(expiresAt);
}

/// When a share started at [now] for [duration] ends.
///
/// "Today" ends at 6 PM, as on the canvas; from 5 PM, with less than an
/// hour of that left, it runs to midnight instead.
DateTime expiresAtFor(ShareDuration duration, DateTime now) =>
    switch (duration) {
      ShareDuration.minutes15 => now.add(const Duration(minutes: 15)),
      ShareDuration.hour1 => now.add(const Duration(hours: 1)),
      ShareDuration.today =>
        now.hour < 17
            ? DateTime(now.year, now.month, now.day, 18)
            : DateTime(now.year, now.month, now.day + 1),
      ShareDuration.always => now.add(alwaysWindow),
    };

abstract interface class ShareRepository {
  /// Your share, or null. May be past its expiry until the server deletes
  /// it; check [Share.isActiveAt].
  Stream<Share?> watchMine(String uid);

  Future<void> start(Share share);
  Future<void> stop(String uid);

  /// Pushes an "Always" share's end to [expiresAt].
  Future<void> extend(String uid, DateTime expiresAt);

  /// Changes who sees your share (Privacy's per-person switches). Never
  /// empty: with nobody left, stop it instead.
  Future<void> setAudience(String uid, List<String> audienceIds);
}
