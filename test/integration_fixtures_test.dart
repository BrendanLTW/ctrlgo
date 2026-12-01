import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../integration_test/fixtures.g.dart';
import 'helpers/fixtures.dart';

/// The integration test runs on a device with copies of the fixtures; this
/// fails when a fixture changes and the copy doesn't. Fix: run
/// `tool/embed_fixtures.py`.
void main() {
  for (final (copy, path) in [
    (autocompleteKlcc, 'places/autocomplete_klcc.json'),
    (carRoutes, 'routes/car_bangsar_south_klcc.json'),
    (walkRoutes, 'routes/walk_bangsar_south_klcc.json'),
    (speedLimits, 'roads/speed_limits_bangsar_south_klcc.json'),
  ]) {
    test('$path is embedded as is', () {
      expect(jsonDecode(copy), fixtureJson(path));
    });
  }
}
