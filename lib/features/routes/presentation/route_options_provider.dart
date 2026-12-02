import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'route_options_provider.g.dart';

/// One trip: where from, where to, how.
typedef RouteQuery = ({
  Waypoint from,
  Waypoint to,
  TravelMode mode,
  RoutePrefs prefs,
});

/// The options for [query]. No automatic retry: each attempt is a paid
/// request, and NoRoute has a Try again that calls `ref.invalidate`.
@Riverpod(retry: _noRetry)
Future<List<RouteOption>> routeOptions(Ref ref, RouteQuery query) => ref
    .watch(routesRepositoryProvider)
    .routes(
      from: query.from,
      to: query.to,
      mode: query.mode,
      prefs: query.prefs,
    );

Duration? _noRetry(int retryCount, Object error) => null;
