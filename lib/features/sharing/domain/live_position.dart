import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_position.freezed.dart';

/// Where a sharer last was (PRD §7 LivePosition).
@freezed
abstract class LivePosition with _$LivePosition {
  const factory({
    required String ownerId,
    required double lat,
    required double lng,
    required double accuracyM,
    required DateTime updatedAt,
    double? headingDeg,
    double? speedKmh,

    /// 0–100, when the phone says.
    int? battery,
  }) = _LivePosition;

  const new _();

  /// Older than [staleAfter]: shown faded with its age, never as live.
  bool isStaleAt(DateTime now) => now.difference(updatedAt) > staleAfter;
}

/// Balanced publishes at least every [PublishThrottle.heartbeat] even when
/// still, so twice that without an update means something's wrong (closed
/// app, no signal).
const staleAfter = Duration(minutes: 10);

/// Balanced mode (PRD §6, the default; Real time and Saver are FR-28):
/// every 30 s while moving, paused when still, with a heartbeat so a
/// friend sitting still doesn't look gone.
class PublishThrottle {
  static const interval = Duration(seconds: 30);
  static const heartbeat = Duration(minutes: 5);

  /// Closer than this to the last published fix counts as still. Above
  /// GPS jitter, below a short walk in 30 s.
  static const stillWithinM = 25.0;

  GeoPosition? _last;

  /// Whether [fix] should be published, given what was published before.
  /// Records it when it should.
  bool offer(GeoPosition fix) {
    final last = _last;
    final publish =
        last == null ||
        switch (fix.timestamp.difference(last.timestamp)) {
          final elapsed when elapsed < interval => false,
          final elapsed when elapsed >= heartbeat => true,
          _ =>
            distanceMeters(last.lat, last.lng, fix.lat, fix.lng) >=
                stillWithinM,
        };
    if (publish) _last = fix;
    return publish;
  }
}

/// A friend's share that includes you, and their position if it's live.
@freezed
abstract class SharedWithMe with _$SharedWithMe {
  const factory({required Share share, LivePosition? position}) = _SharedWithMe;
}

abstract interface class LivePositionRepository {
  Future<void> publish(LivePosition position);

  /// Removes [uid]'s position (sharing stopped).
  Future<void> clear(String uid);

  /// Shares that include [me], running or just ended.
  Stream<List<Share>> watchSharesWith(String me);

  /// [ownerId]'s position, while you may see it.
  Stream<LivePosition?> watch(String ownerId);
}
