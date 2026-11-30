import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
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
  });

  final RouteOption route;
  final String destination;

  /// Null until the first fix after Start.
  final GuidanceState? guidance;
  final GeoPosition? position;
}

/// The active navigation, or null. Kept alive so the drive survives
/// leaving the Navigate screen for the route overview.
@Riverpod(keepAlive: true)
class NavigationSession extends _$NavigationSession {
  GuidanceEngine? _engine;
  ProviderSubscription<AsyncValue<GeoPosition>>? _fixes;

  @override
  NavSession? build() {
    ref.onDispose(() => _fixes?.close());
    return null;
  }

  void start(RouteOption route, {required String destination}) {
    _fixes?.close();
    _engine = GuidanceEngine(route);
    state = NavSession(route: route, destination: destination);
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

  void _update(GeoPosition fix) {
    final engine = _engine;
    final session = state;
    if (engine == null || session == null) return;
    state = NavSession(
      route: session.route,
      destination: session.destination,
      guidance: engine.update(fix, now: ref.read(clockProvider).now()),
      position: fix,
    );
  }
}
