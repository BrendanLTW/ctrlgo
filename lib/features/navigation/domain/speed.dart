import 'package:ctrlgo/features/routes/domain/route_option.dart';

/// Posted limits along one route, by distance from its start.
class SpeedLimitProfile {
  /// [limits] are (metres along, km/h or null where unknown), any order.
  new(List<({double alongM, int? kmh})> limits)
    : _limits = [...limits]..sort((a, b) => a.alongM.compareTo(b.alongM));

  static final empty = SpeedLimitProfile(const []);

  final List<({double alongM, int? kmh})> _limits;

  /// The limit in force [alongM] metres into the route: the last sample at
  /// or before it. Null before the first sample or where unknown.
  int? at(double alongM) {
    int? kmh;
    for (final l in _limits) {
      if (l.alongM > alongM) break;
      kmh = l.kmh;
    }
    return kmh;
  }
}

abstract interface class SpeedLimitRepository {
  /// Limits along [route]. Empty (never an error) when they can't be had:
  /// the sign just doesn't show.
  Future<SpeedLimitProfile> limitsAlong(RouteOption route);
}

/// Decides when you're speeding (US-3): more than [marginKmh] over the
/// limit for [hold], and back under it for [hold] before it clears. Holding
/// both ways is the hysteresis: a needle wavering round the line can't make
/// the badge flash red on and off.
class SpeedingMonitor {
  new({this.marginKmh = 5, this.hold = const Duration(seconds: 3)});

  final int marginKmh;
  final Duration hold;

  var _speeding = false;

  /// When the reading first disagreed with [_speeding]; null while it
  /// agrees.
  DateTime? _since;

  bool get speeding => _speeding;

  /// Feed each fix. With no speed or no limit, speeding clears at once:
  /// there's nothing to be over.
  bool update({
    required double? speedKmh,
    required int? limitKmh,
    required DateTime now,
  }) {
    if (speedKmh == null || limitKmh == null) {
      _since = null;
      return _speeding = false;
    }
    final over = speedKmh > limitKmh + marginKmh;
    if (over == _speeding) {
      _since = null;
    } else {
      _since ??= now;
      if (now.difference(_since!) >= hold) {
        _speeding = over;
        _since = null;
      }
    }
    return _speeding;
  }
}
