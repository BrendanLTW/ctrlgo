/// The turn banner's distance as (number, unit): "450" and "m", or "1.2"
/// and "km". Under a kilometre it's rounded to 10 m, which is as precise
/// as a driver can use.
(String, String) distanceParts(double metres) {
  final text = formatDistance(metres.round());
  final space = text.lastIndexOf(' ');
  return (text.substring(0, space), text.substring(space + 1));
}

/// "850 m", "6.8 km", "24 km" (DESIGN §8: km and m, no long decimals).
String formatDistance(int metres) {
  if (metres < 1000) return '${(metres / 10).round() * 10} m';
  final km = metres / 1000;
  return km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';
}
