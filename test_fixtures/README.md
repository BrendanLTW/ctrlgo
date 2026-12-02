# Test fixtures

- `bangsar_south_klcc.gpx`: hand-placed approximation of the demo drive (see its `<desc>`).
- `places/autocomplete_klcc.json`: hand-written in the documented Places API (New) autocomplete response format, with made-up place IDs. Replace with a recorded response once a key exists.
- `routes/car_bangsar_south_klcc.json`, `routes/walk_bangsar_south_klcc.json`: hand-written in the documented Routes API computeRoutes format. Polylines are encoded from hand-placed points (the car's recommended route is the demo GPX), not real roads.
- `roads/speed_limits_bangsar_south_klcc.json`: hand-written in the documented Roads API speedLimits format for the car route's 52 samples (every 150 m plus the end); limits per road are plausible, not official. Sample 3 is left unsnapped on purpose.
- `places/nearby_parking_klcc.json`: hand-written in the documented Places API (New) searchNearby format; one car park near Suria KLCC with a made-up id.
- `routes/car_recorded_bangsar_south_klcc.json`, `routes/car_avoid_tolls_bangsar_south_klcc.json`, `routes/motorcycle_bangsar_south_klcc.json`: **recorded** from the Routes API on 2026-12-02 (Bangsar South 3.1105,101.666 → 3.158,101.7115), with the app's request and field mask; car without and with `avoidTolls`, and `TWO_WHEELER`. They show what Malaysia returns: toll warnings on every car route, none for motorcycles, no `tollInfo`.
