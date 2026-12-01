/// Decides when you've left the route (US-3, FR-16): more than [thresholdM]
/// from it for [hold]. Fires once per time you leave; coming back within
/// the threshold re-arms it. GPS drift past 50 m for a moment, or a tunnel's
/// bad fix, doesn't trigger a reroute; a missed turn does.
class OffRouteDetector {
  new({this.thresholdM = 50, this.hold = const Duration(seconds: 5)});

  final double thresholdM;
  final Duration hold;

  DateTime? _since;
  var _fired = false;

  /// True exactly once, at the moment a reroute is due.
  bool update(double offRouteM, DateTime now) {
    if (offRouteM <= thresholdM) {
      _since = null;
      _fired = false;
      return false;
    }
    _since ??= now;
    if (_fired || now.difference(_since!) < hold) return false;
    _fired = true;
    return true;
  }

  /// After a failed fetch: still off route, so try again after [hold].
  void rearm(DateTime now) {
    _fired = false;
    _since = now;
  }
}
