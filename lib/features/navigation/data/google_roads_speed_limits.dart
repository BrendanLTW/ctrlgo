import 'dart:math';

import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/features/navigation/domain/speed.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:dio/dio.dart';

/// Roads API speedLimits:
/// https://developers.google.com/maps/documentation/roads/speed-limits
///
/// One request per route: the route is sampled every [spacingM] (wider on
/// long routes, as a request takes at most 100 points), and each sample
/// gets its road's limit.
class GoogleRoadsSpeedLimits implements SpeedLimitRepository {
  new(
    this._dio, {
    required this._apiKey,
    this._appHeaders = const {},
    this.spacingM = 150,
  });

  static const url = 'https://roads.googleapis.com/v1/speedLimits';
  static const maxPoints = 100;

  final Dio _dio;
  final String _apiKey;
  final Map<String, String> _appHeaders;
  final double spacingM;

  @override
  Future<SpeedLimitProfile> limitsAlong(RouteOption route) async {
    final samples = sampleAlong(route, spacingM: spacingM);
    if (samples.isEmpty) return SpeedLimitProfile.empty;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        url,
        options: Options(headers: _appHeaders),
        queryParameters: {
          'path': [for (final s in samples) '${s.lat},${s.lng}'].join('|'),
          'units': 'KPH',
          'key': _apiKey,
        },
      );
      return parseSpeedLimits(response.data ?? const {}, samples);
    } on DioException {
      // No limits is fine: the sign stays hidden (US-3 still works).
      return SpeedLimitProfile.empty;
    }
  }
}

typedef RouteSample = ({double lat, double lng, double alongM});

/// Points every [spacingM] along [route], plus its end; spaced wider when
/// that would be more than [GoogleRoadsSpeedLimits.maxPoints].
List<RouteSample> sampleAlong(RouteOption route, {required double spacingM}) {
  final pts = route.points;
  if (pts.length < 2) return const [];
  final lengths = [
    for (var i = 0; i + 1 < pts.length; i++)
      distanceMeters(pts[i].lat, pts[i].lng, pts[i + 1].lat, pts[i + 1].lng),
  ];
  final total = lengths.fold<double>(0, (a, b) => a + b);
  // maxPoints - 2 gaps, not - 1: rounding can sneak one more sample in
  // under the total, and the end point still has to fit.
  final step = max(spacingM, total / (GoogleRoadsSpeedLimits.maxPoints - 2));

  final out = <RouteSample>[];
  var seg = 0;
  var segStart = 0.0;
  for (var d = 0.0; d < total; d += step) {
    while (seg < lengths.length - 1 && segStart + lengths[seg] < d) {
      segStart += lengths[seg++];
    }
    final t = lengths[seg] == 0 ? 0.0 : (d - segStart) / lengths[seg];
    final (a, b) = (pts[seg], pts[seg + 1]);
    out.add((
      lat: a.lat + (b.lat - a.lat) * t,
      lng: a.lng + (b.lng - a.lng) * t,
      alongM: d,
    ));
  }
  return out..add((lat: pts.last.lat, lng: pts.last.lng, alongM: total));
}

/// Joins each snapped point (by the sample it came from) to its road's
/// limit. Samples the API couldn't place on a road get no limit.
SpeedLimitProfile parseSpeedLimits(
  Map<String, dynamic> json,
  List<RouteSample> samples,
) {
  final byPlace = {
    for (final l in [
      ...?json['speedLimits'] as List?,
    ].cast<Map<String, dynamic>>())
      l['placeId'] as String: (l['speedLimit'] as num).round(),
  };
  return SpeedLimitProfile([
    for (final p in [
      ...?json['snappedPoints'] as List?,
    ].cast<Map<String, dynamic>>())
      if (p['originalIndex'] case final int i when i < samples.length)
        (alongM: samples[i].alongM, kmh: byPlace[p['placeId']]),
  ]);
}
