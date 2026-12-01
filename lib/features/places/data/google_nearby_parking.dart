import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/features/places/domain/parking.dart';
import 'package:dio/dio.dart';

/// Places API (New) searchNearby, ranked by distance:
/// https://developers.google.com/maps/documentation/places/web-service/nearby-search
class GoogleNearbyParking implements NearbyParkingRepository {
  new(this._dio, {required this._apiKey, this._appHeaders = const {}});

  static const url = 'https://places.googleapis.com/v1/places:searchNearby';
  static const fieldMask = 'places.id,places.displayName,places.location';

  final Dio _dio;
  final String _apiKey;
  final Map<String, String> _appHeaders;

  @override
  Future<ParkingSpot?> nearest(
    double lat,
    double lng, {
    double radiusM = 500,
  }) async {
    try {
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
          'includedTypes': ['parking'],
          'maxResultCount': 1,
          'rankPreference': 'DISTANCE',
          'locationRestriction': {
            'circle': {
              'center': {'latitude': lat, 'longitude': lng},
              'radius': radiusM,
            },
          },
        },
      );
      return parseNearestParking(response.data ?? const {}, lat, lng);
    } on DioException {
      // Arrived still works without the row.
      return null;
    }
  }
}

ParkingSpot? parseNearestParking(
  Map<String, dynamic> json,
  double fromLat,
  double fromLng,
) {
  final first = [...?json['places'] as List?]
      .cast<Map<String, dynamic>>()
      .firstOrNull;
  if (first == null) return null;
  final at = first['location'] as Map<String, dynamic>;
  final (lat, lng) = (
    (at['latitude'] as num).toDouble(),
    (at['longitude'] as num).toDouble(),
  );
  return (
    placeId: first['id'] as String,
    name:
        (first['displayName'] as Map<String, dynamic>?)?['text'] as String? ??
        '',
    lat: lat,
    lng: lng,
    distanceM: distanceMeters(fromLat, fromLng, lat, lng),
  );
}
