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
      'routes.travelAdvisory.speedReadingIntervals';

  final Dio _dio;
  final String _apiKey;
  final Map<String, String> _appHeaders;

  @override
  Future<List<RouteOption>> routes({
    required Waypoint from,
    required Waypoint to,
    required TravelMode mode,
  }) async {
    final drive = mode == TravelMode.car;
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
        'travelMode': drive ? 'DRIVE' : 'WALK',
        // Traffic only applies to driving, and the API rejects it for WALK.
        if (drive) ...{
          'routingPreference': 'TRAFFIC_AWARE',
          'extraComputations': ['TRAFFIC_ON_POLYLINE'],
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
  return RouteOption(
    duration: duration,
    typicalDuration: r['staticDuration'] == null
        ? duration
        : _seconds(r['staticDuration']),
    distanceM: r['distanceMeters'] as int? ?? 0,
    points: decodePolyline(polyline['encodedPolyline'] as String? ?? ''),
    via: r['description'] as String? ?? '',
    recommended: labels.contains('DEFAULT_ROUTE'),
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
