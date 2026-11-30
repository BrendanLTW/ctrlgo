import 'package:ctrlgo/features/routes/domain/route_option.dart';

/// Decodes Google's encoded polyline format (precision 5):
/// https://developers.google.com/maps/documentation/utilities/polylinealgorithm
///
/// Each value is a delta from the previous point, zig-zag encoded so the
/// sign sits in the lowest bit, then split into 5-bit chunks with 0x20 as
/// "more follows" and 63 added to make printable ASCII.
List<LatLngPoint> decodePolyline(String encoded) {
  final points = <LatLngPoint>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  int next() {
    var result = 0;
    var shift = 0;
    int chunk;
    do {
      if (index >= encoded.length) {
        throw FormatException('Truncated polyline', encoded, index);
      }
      chunk = encoded.codeUnitAt(index++) - 63;
      result |= (chunk & 0x1f) << shift;
      shift += 5;
    } while (chunk >= 0x20);
    return (result & 1) != 0 ? ~(result >> 1) : result >> 1;
  }

  while (index < encoded.length) {
    lat += next();
    lng += next();
    points.add((lat: lat / 1e5, lng: lng / 1e5));
  }
  return points;
}
