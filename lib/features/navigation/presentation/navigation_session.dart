import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
import 'package:ctrlgo/features/navigation/domain/rerouting.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/presentation/route_prefs_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'navigation_session.g.dart';

/// What changed when a new route replaced the old one (`NavReroute`).
typedef RerouteNotice = ({Duration change, String via, DateTime eta});

/// A drive in progress: the route, where it goes, and the latest guidance.
@immutable
class NavSession {
  const new({
    required this.route,
    required this.destination,
    required this.to,
    required this.mode,
    required this.startedAt,
    this.arrivedAt,
    this.drivenM = 0,
    this.guidance,
    this.position,
    this.limits,
    this.speeding = false,
    this.rerouting = false,
    this.missed,
    this.notice,
  });

  final RouteOption route;
  final String destination;

  /// Where the route ends, kept to ask for a new route from where you are.
  final Waypoint to;
  final TravelMode mode;

  /// For the Arrived summary: when you set off and got there, and how far
  /// you actually went (summed fix to fix, so detours count).
  final DateTime startedAt;
  final DateTime? arrivedAt;
  final double drivenM;

  /// Null until the first fix after Start.
  final GuidanceState? guidance;
  final GeoPosition? position;

  /// Posted limits along the route; null until fetched.
  final SpeedLimitProfile? limits;
  final bool speeding;

  /// A new route is being fetched.
  final bool rerouting;

  /// The manoeuvre you missed, for "You missed the turn onto …".
  final RouteStep? missed;

  /// Shown after a reroute until dismissed or timed out.
  final RerouteNotice? notice;

  /// The limit where you are, if known.
  int? get limitKmh => switch ((limits, guidance)) {
    (final l?, final g?) => l.at(g.alongM),
    _ => null,
  };

  NavSession copyWith({
    RouteOption? route,
    DateTime? arrivedAt,
    double? drivenM,
    GuidanceState? guidance,
    GeoPosition? position,
    SpeedLimitProfile? limits,
    bool? speeding,
    bool? rerouting,
    RouteStep? missed,
    RerouteNotice? notice,
    bool clearNotice = false,
  }) => NavSession(
    route: route ?? this.route,
    destination: destination,
    to: to,
    mode: mode,
    startedAt: startedAt,
    arrivedAt: arrivedAt ?? this.arrivedAt,
    drivenM: drivenM ?? this.drivenM,
    guidance: guidance ?? this.guidance,
    position: position ?? this.position,
    // A new route's limits are fetched afresh.
    limits: route != null ? limits : (limits ?? this.limits),
    speeding: speeding ?? this.speeding,
    rerouting: rerouting ?? this.rerouting,
    missed: missed ?? this.missed,
    notice: clearNotice ? null : (notice ?? this.notice),
  );
}

/// The active navigation, or null. Kept alive so the drive survives
/// leaving the Navigate screen for the route overview.
@Riverpod(keepAlive: true)
class NavigationSession extends _$NavigationSession {
  /// How long the "New route" card stays if not dismissed.
  static const noticeFor = Duration(seconds: 10);

  GuidanceEngine? _engine;
  SpeedingMonitor _speeding = SpeedingMonitor();
  OffRouteDetector _offRoute = OffRouteDetector();
  ProviderSubscription<AsyncValue<GeoPosition>>? _fixes;
  Timer? _noticeTimer;

  @override
  NavSession? build() {
    ref.onDispose(() {
      _fixes?.close();
      _noticeTimer?.cancel();
    });
    return null;
  }

  void start(
    RouteOption route, {
    required String destination,
    required Waypoint to,
    required TravelMode mode,
  }) {
    _fixes?.close();
    _useRoute(route);
    state = NavSession(
      route: route,
      destination: destination,
      to: to,
      mode: mode,
      startedAt: ref.read(clockProvider).now(),
    );
    unawaited(_loadLimits(route));
    _fixes = ref.listen(currentPositionProvider, (_, next) {
      if (next.value case final fix?) _update(fix);
    }, fireImmediately: true);
  }

  void end() {
    _fixes?.close();
    _fixes = null;
    _engine = null;
    _noticeTimer?.cancel();
    state = null;
  }

  void dismissNotice() {
    _noticeTimer?.cancel();
    if (state case final s?) state = s.copyWith(clearNotice: true);
  }

  void _useRoute(RouteOption route) {
    _engine = GuidanceEngine(route);
    _speeding = SpeedingMonitor();
    _offRoute = OffRouteDetector();
  }

  /// Once per route (PRD: Roads API); the sign appears when they arrive.
  Future<void> _loadLimits(RouteOption route) async {
    final limits = await ref
        .read(speedLimitRepositoryProvider)
        .limitsAlong(route);
    if (state?.route == route) state = state!.copyWith(limits: limits);
  }

  void _update(GeoPosition fix) {
    final engine = _engine;
    final session = state;
    if (engine == null || session == null) return;
    final now = ref.read(clockProvider).now();
    final guidance = engine.update(fix, now: now);
    final last = session.position;
    final step = last == null
        ? 0.0
        : distanceMeters(last.lat, last.lng, fix.lat, fix.lng);
    final next = session.copyWith(
      guidance: guidance,
      position: fix,
      // A jump of over 200 m between fixes is a GPS glitch, not driving.
      drivenM: session.drivenM + (step < 200 ? step : 0),
      arrivedAt: guidance.arrived ? (session.arrivedAt ?? now) : null,
    );
    state = next.copyWith(
      speeding: _speeding.update(
        speedKmh: fix.speedKmh,
        limitKmh: next.limitKmh,
        now: now,
      ),
    );
    if (!session.rerouting &&
        !guidance.arrived &&
        _offRoute.update(guidance.offRouteM, now)) {
      unawaited(_reroute(fix, missed: _missed(guidance)));
    }
  }

  /// The turn you missed: one you passed within the last 150 m. Driving
  /// straight past a turn still projects a little way onto the road you
  /// should have taken, so the turn counts as "passed" by the time the
  /// reroute fires. Null (just "You left the route") otherwise.
  static RouteStep? _missed(GuidanceState g) => switch (g.passed) {
    final p? when p.maneuver != Maneuver.depart && g.passedM <= 150 => p,
    _ => null,
  };

  /// Asks for a route from [fix] to the same destination and swaps it in.
  Future<void> _reroute(GeoPosition fix, {required RouteStep? missed}) async {
    final before = state!;
    state = NavSession(
      route: before.route,
      destination: before.destination,
      to: before.to,
      mode: before.mode,
      startedAt: before.startedAt,
      arrivedAt: before.arrivedAt,
      drivenM: before.drivenM,
      guidance: before.guidance,
      position: before.position,
      limits: before.limits,
      speeding: before.speeding,
      rerouting: true,
      missed: missed,
      notice: before.notice,
    );
    try {
      final routes = await ref
          .read(routesRepositoryProvider)
          .routes(
            from: Waypoint.at(fix.lat, fix.lng),
            to: before.to,
            mode: before.mode,
            // The way back keeps to what you asked to avoid.
            prefs: ref.read(routePrefsControllerProvider),
          );
      final current = state;
      // Ended, or a different drive started, while we waited.
      if (current == null || current.to != before.to) return;
      final route = routes.firstOrNull;
      if (route == null) throw StateError('no route back');

      final now = ref.read(clockProvider).now();
      _useRoute(route);
      state = current.copyWith(
        route: route,
        rerouting: false,
        notice: (
          // Against the time left on the old route when you left it.
          change:
              route.duration - (before.guidance?.remaining ?? Duration.zero),
          via: route.via,
          eta: now.add(route.duration),
        ),
      );
      _noticeTimer?.cancel();
      _noticeTimer = Timer(noticeFor, dismissNotice);
      unawaited(_loadLimits(route));
      _update(fix);
    } on Object {
      // Offline or no route: keep guiding on the old one and try again if
      // you're still off it in another few seconds.
      _offRoute.rearm(ref.read(clockProvider).now());
      if (state case final s?) state = s.copyWith(rerouting: false);
    }
  }
}
