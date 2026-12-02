import 'package:ctrlgo/features/routes/domain/polyline.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:dio/dio.dart';

/// Routes API computeRoutes:
/// https://developers.google.com/maps/documentation/routes/compute_route_directions
class GoogleRoutesRepository implements RoutesRepository {
  new(this._dio, {required this._apiKey, this._appHeaders = const {}});

  static const url =
      'https://routes.googleapis.com/directions/v2:computeRoutes';

  /// Only what RouteOption needs; the API bills by the fields asked for.
  static const fieldMask =
      'routes.duration,routes.staticDuration,routes.distanceMeters,'
      'routes.polyline.encodedPolyline,routes.description,routes.routeLabels,'
      'routes.warnings,'
      'routes.travelAdvisory.speedReadingIntervals,'
      'routes.legs.steps.navigationInstruction,'
      'routes.legs.steps.distanceMeters,'
      'routes.legs.steps.startLocation';

  final Dio _dio;
  final String _apiKey;
  final Map<String, String> _appHeaders;

  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
    RoutePrefs prefs = const RoutePrefs(),
  }) async {
    final drive = mode.drives;
    final response = await _dio.post<Map<String, dynamic>>(
      url,
      options: Options(
        headers: {
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': fieldMask,
          ..._appHeaders,
        },
      ),
      data: {
        'origin': _waypoint(from),
        'destination': _waypoint(to),
        'travelMode': switch (mode) {
          TravelMode.car => 'DRIVE',
          // Malaysia has two-wheeler routes (checked 2026-12-02).
          TravelMode.motorcycle => 'TWO_WHEELER',
          TravelMode.walk => 'WALK',
        },
        // Traffic and avoidances only apply on the road; the API rejects
        // them for WALK.
        if (drive) ...{
          'routingPreference': 'TRAFFIC_AWARE',
          'extraComputations': ['TRAFFIC_ON_POLYLINE'],
          'routeModifiers': {
            'avoidTolls': prefs.avoidTolls,
            'avoidHighways': prefs.avoidHighways,
            'avoidFerries': prefs.avoidFerries,
          },
        },
        'computeAlternativeRoutes': true,
        'languageCode': 'en',
        'units': 'METRIC',
      },
    );
    return parseRoutes(response.data ?? const {});
  }

  static Map<String, Object> _waypoint(Waypoint w) => switch (w) {
    WaypointAt(:final lat, :final lng) => {
      'location': {
        'latLng': {'latitude': lat, 'longitude': lng},
      },
    },
    WaypointPlace(:final placeId) => {'placeId': placeId},
  };
}

/// Route options from a computeRoutes response, at most three, recommended
/// first.
List<RouteOption> parseRoutes(Map<String, dynamic> json) {
  final routes = [
    for (final r in [...?json['routes'] as List?].cast<Map<String, dynamic>>())
      _route(r),
  ]..sort((a, b) => (b.recommended ? 1 : 0) - (a.recommended ? 1 : 0));
  return routes.take(3).toList();
}

RouteOption _route(Map<String, dynamic> r) {
  final polyline = r['polyline'] as Map<String, dynamic>? ?? const {};
  final advisory = r['travelAdvisory'] as Map<String, dynamic>? ?? const {};
  final labels = [...?(r['routeLabels'] as List?)?.cast<String>()];
  final duration = _seconds(r['duration']);
  final points = decodePolyline(polyline['encodedPolyline'] as String? ?? '');
  return RouteOption(
    duration: duration,
    typicalDuration: r['staticDuration'] == null
        ? duration
        : _seconds(r['staticDuration']),
    distanceM: r['distanceMeters'] as int? ?? 0,
    points: points,
    steps: _steps(r, points),
    via: r['description'] as String? ?? '',
    recommended: labels.contains('DEFAULT_ROUTE'),
    // No toll field for Malaysia, only this warning (in the English the
    // request asks for); tollInfo comes back empty.
    hasTolls: [...?(r['warnings'] as List?)?.cast<String>()]
        .any((w) => w.toLowerCase().contains('toll')),
    traffic: [
      for (final i in [
        ...?advisory['speedReadingIntervals'] as List?,
      ].cast<Map<String, dynamic>>())
        (
          // The API leaves out zero values.
          start: i['startPolylinePointIndex'] as int? ?? 0,
          end: i['endPolylinePointIndex'] as int? ?? 0,
          level: switch (i['speed']) {
            'SLOW' => TrafficLevel.moderate,
            'TRAFFIC_JAM' => TrafficLevel.heavy,
            _ => TrafficLevel.clear,
          },
        ),
    ],
  );
}

/// The API writes durations as "1065s".
Duration _seconds(Object? value) {
  final text = value as String? ?? '0s';
  return Duration(seconds: int.parse(text.substring(0, text.length - 1)));
}

/// Steps from every leg, each pinned to the route polyline point nearest
/// its start. Searching only forward from the last step keeps a route that
/// passes the same spot twice in order.
List<RouteStep> _steps(Map<String, dynamic> r, List<LatLngPoint> points) {
  final steps = <RouteStep>[];
  var from = 0;
  for (final leg in [...?r['legs'] as List?].cast<Map<String, dynamic>>()) {
    for (final s in [...?leg['steps'] as List?].cast<Map<String, dynamic>>()) {
      final nav = s['navigationInstruction'] as Map<String, dynamic>? ?? {};
      final start =
          (s['startLocation'] as Map<String, dynamic>?)?['latLng']
              as Map<String, dynamic>?;
      if (start != null && points.isNotEmpty) {
        from = _nearestFrom(
          points,
          from,
          (start['latitude'] as num).toDouble(),
          (start['longitude'] as num).toDouble(),
        );
      }
      steps.add(
        RouteStep(
          maneuver: _maneuver(nav['maneuver'] as String?),
          instruction: nav['instructions'] as String? ?? '',
          distanceM: s['distanceMeters'] as int? ?? 0,
          startIndex: from,
        ),
      );
    }
  }
  return steps;
}

int _nearestFrom(List<LatLngPoint> points, int from, double lat, double lng) {
  var best = from;
  var bestD = double.infinity;
  for (var i = from; i < points.length; i++) {
    final dLat = points[i].lat - lat;
    final dLng = points[i].lng - lng;
    // Squared degrees are enough to compare neighbours.
    final d = dLat * dLat + dLng * dLng;
    if (d < bestD) (best, bestD) = (i, d);
  }
  return best;
}

Maneuver _maneuver(String? m) => switch (m) {
  'DEPART' => Maneuver.depart,
  'STRAIGHT' => Maneuver.straight,
  'TURN_LEFT' => Maneuver.turnLeft,
  'TURN_RIGHT' => Maneuver.turnRight,
  'TURN_SLIGHT_LEFT' => Maneuver.slightLeft,
  'TURN_SLIGHT_RIGHT' => Maneuver.slightRight,
  'TURN_SHARP_LEFT' => Maneuver.sharpLeft,
  'TURN_SHARP_RIGHT' => Maneuver.sharpRight,
  'UTURN_LEFT' => Maneuver.uTurnLeft,
  'UTURN_RIGHT' => Maneuver.uTurnRight,
  'RAMP_LEFT' => Maneuver.rampLeft,
  'RAMP_RIGHT' => Maneuver.rampRight,
  'FORK_LEFT' => Maneuver.forkLeft,
  'FORK_RIGHT' => Maneuver.forkRight,
  'MERGE' => Maneuver.merge,
  'ROUNDABOUT_LEFT' => Maneuver.roundaboutLeft,
  'ROUNDABOUT_RIGHT' => Maneuver.roundaboutRight,
  'FERRY' || 'FERRY_TRAIN' => Maneuver.ferry,
  'NAME_CHANGE' => Maneuver.nameChange,
  _ => Maneuver.unknown,
};
