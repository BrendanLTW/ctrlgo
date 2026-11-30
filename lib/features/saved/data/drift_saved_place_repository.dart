import 'package:ctrlgo/core/db/app_database.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:drift/drift.dart';

class DriftSavedPlaceRepository implements SavedPlaceRepository {
  new(this._db);

  final AppDatabase _db;

  $SavedPlacesTable get _t => _db.savedPlaces;

  @override
  Stream<List<SavedPlace>> watchAll() => _db
      .select(_t)
      .watch()
      .map(
        (rows) => rows.map(_toDomain).toList()
          ..sort(
            (a, b) => switch ((a.kind.index, b.kind.index)) {
              // Home (0) and Work (1) first; the rest by name.
              (final x, final y) when x < 2 || y < 2 => x.compareTo(y),
              _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            },
          ),
      );

  @override
  Future<SavedPlace?> get(int id) async {
    final row = await (_db.select(
      _t,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<int> save(SavedPlace place) => _db.transaction(() async {
    await _makeRoomFor(place);
    final row = _toCompanion(place);
    if (place.id == null) return await _db.into(_t).insert(row);
    await _db.into(_t).insertOnConflictUpdate(row);
    return place.id!;
  });

  @override
  Future<SavedPlace?> delete(int id) => _db.transaction(() async {
    final place = await get(id);
    if (place != null) {
      await (_db.delete(_t)..where((r) => r.id.equals(id))).go();
    }
    return place;
  });

  @override
  Future<void> restore(SavedPlace place) async {
    assert(place.id != null, 'restore takes a place that was stored');
    await save(place);
  }

  /// One Home, one Work: a new one turns the old one into a favourite.
  Future<void> _makeRoomFor(SavedPlace place) async {
    if (!place.kind.isUnique) return;
    await (_db.update(_t)..where(
          (r) =>
              r.kind.equals(place.kind.name) &
              (place.id == null
                  ? const Constant(true)
                  : r.id.equals(place.id!).not()),
        ))
        .write(SavedPlacesCompanion(kind: Value(PlaceKind.favourite.name)));
  }

  SavedPlace _toDomain(SavedPlaceRow r) => SavedPlace(
    id: r.id,
    name: r.name,
    lat: r.lat,
    lng: r.lng,
    kind: PlaceKind.values.byName(r.kind),
    tone: PlaceTone.values.byName(r.tone),
    placeId: r.placeId,
    address: r.address,
  );

  SavedPlacesCompanion _toCompanion(SavedPlace p) => SavedPlacesCompanion(
    id: p.id == null ? const Value.absent() : Value(p.id!),
    name: Value(p.name.trim()),
    lat: Value(p.lat),
    lng: Value(p.lng),
    kind: Value(p.kind.name),
    tone: Value(p.tone.name),
    placeId: Value(p.placeId),
    address: Value(p.address),
  );
}
