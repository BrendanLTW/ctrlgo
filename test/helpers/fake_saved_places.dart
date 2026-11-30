import 'dart:async';

import 'package:ctrlgo/core/location/geo_position.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/features/routes/domain/travel_time_repository.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';

/// In-memory saved places for widget tests, with the same one-Home rule;
/// the real rule is proven against SQLite in the repository test.
class FakeSavedPlaceRepository implements SavedPlaceRepository {
  new([List<SavedPlace> initial = const []]) {
    for (final p in initial) {
      final id = p.id ?? _next++;
      byId[id] = p.copyWith(id: id);
      if (id >= _next) _next = id + 1;
    }
  }

  final Map<int, SavedPlace> byId = {};
  int _next = 1;
  final _changes = StreamController<void>.broadcast();

  List<SavedPlace> get _sorted => byId.values.toList()
    ..sort((a, b) {
      if (a.kind.isUnique || b.kind.isUnique) {
        return a.kind.index.compareTo(b.kind.index);
      }
      return a.name.compareTo(b.name);
    });

  @override
  Stream<List<SavedPlace>> watchAll() async* {
    yield _sorted;
    await for (final _ in _changes.stream) {
      yield _sorted;
    }
  }

  @override
  Future<SavedPlace?> get(int id) async => byId[id];

  @override
  Future<int> save(SavedPlace place) async {
    final id = place.id ?? _next++;
    if (place.kind.isUnique) {
      for (final e in byId.entries.toList()) {
        if (e.key != id && e.value.kind == place.kind) {
          byId[e.key] = e.value.copyWith(kind: PlaceKind.favourite);
        }
      }
    }
    byId[id] = place.copyWith(id: id, name: place.name.trim());
    _changes.add(null);
    return id;
  }

  @override
  Future<SavedPlace?> delete(int id) async {
    final p = byId.remove(id);
    _changes.add(null);
    return p;
  }

  @override
  Future<void> restore(SavedPlace place) => save(place);
}

/// Drive times you set by hand; counts how often it was asked.
class FakeTravelTimes implements TravelTimeRepository {
  Duration? time;
  int asked = 0;

  @override
  Future<Duration?> drivingTime({
    required GeoPosition from,
    required LatLngPoint to,
  }) async {
    asked++;
    return time;
  }
}
