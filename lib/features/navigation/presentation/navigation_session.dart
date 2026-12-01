import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'navigation_session.g.dart';

/// A drive in progress: the route, where it goes, and the latest guidance.
@immutable
class NavSession {
  const new({
    required this.route,
    required this.destination,
    this.guidance,
    this.position,
    this.limits,
    this.speeding = false,
  });

  final RouteOption route;
  final String destination;

  /// Null until the first fix after Start.
  final GuidanceState? guidance;
  final GeoPosition? position;

  /// Posted limits along the route; null until fetched.
  final SpeedLimitProfile? limits;
  final bool speeding;

  /// The limit where you are, if known.
  int? get limitKmh => switch ((limits, guidance)) {
    (final l?, final g?) => l.at(g.alongM),
    _ => null,
  };

  NavSession copyWith({
    GuidanceState? guidance,
    GeoPosition? position,
    SpeedLimitProfile? limits,
    bool? speeding,
  }) => NavSession(
    route: route,
    destination: destination,
    guidance: guidance ?? this.guidance,
    position: position ?? this.position,
    limits: limits ?? this.limits,
    speeding: speeding ?? this.speeding,
  );
}

/// The active navigation, or null. Kept alive so the drive survives
/// leaving the Navigate screen for the route overview.
@Riverpod(keepAlive: true)
class NavigationSession extends _$NavigationSession {
  GuidanceEngine? _engine;
  SpeedingMonitor _speeding = SpeedingMonitor();
  ProviderSubscription<AsyncValue<GeoPosition>>? _fixes;

  @override
  NavSession? build() {
    ref.onDispose(() => _fixes?.close());
    return null;
  }

  void start(RouteOption route, {required String destination}) {
    _fixes?.close();
    _engine = GuidanceEngine(route);
    _speeding = SpeedingMonitor();
    state = NavSession(route: route, destination: destination);
    unawaited(_loadLimits(route));
    _fixes = ref.listen(currentPositionProvider, (_, next) {
      if (next.value case final fix?) _update(fix);
    }, fireImmediately: true);
  }

  void end() {
    _fixes?.close();
    _fixes = null;
    _engine = null;
    state = null;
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
    final next = session.copyWith(
      guidance: engine.update(fix, now: now),
      position: fix,
    );
    state = next.copyWith(
      speeding: _speeding.update(
        speedKmh: fix.speedKmh,
        limitKmh: next.limitKmh,
        now: now,
      ),
    );
  }
}
