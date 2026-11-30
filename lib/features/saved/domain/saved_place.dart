import 'package:freezed_annotation/freezed_annotation.dart';

part 'saved_place.freezed.dart';

/// PRD §7: at most one Home and one Work; any number of the rest.
enum PlaceKind {
  home,
  work,
  favourite,
  custom;

  /// Home and Work are singletons.
  bool get isUnique => this == home || this == work;
}

/// The six icon colours PlaceEdit offers (canvas swatches).
enum PlaceTone { orange, yellow, green, blue, pink, purple }

@freezed
abstract class SavedPlace with _$SavedPlace {
  const factory({
    required String name,
    required double lat,
    required double lng,

    /// Null until stored.
    int? id,
    @Default(PlaceKind.favourite) PlaceKind kind,
    @Default(PlaceTone.pink) PlaceTone tone,

    /// Provider place id, when the place came from search.
    String? placeId,
    @Default('') String address,
  }) = _SavedPlace;
}

abstract interface class SavedPlaceRepository {
  /// Home, then Work, then the rest by name.
  Stream<List<SavedPlace>> watchAll();

  Future<SavedPlace?> get(int id);

  /// Inserts or updates [place] and returns its id. Saving a Home or Work
  /// turns the previous one into a favourite, so nothing is lost.
  Future<int> save(SavedPlace place);

  /// Removes and returns the place, for Undo.
  Future<SavedPlace?> delete(int id);

  /// Puts a deleted place back under its old id.
  Future<void> restore(SavedPlace place);
}
