import 'package:drift/drift.dart';

/// PRD §7 RecentSearch: a picked place or a searched phrase.
@DataClassName('RecentSearchRow')
class RecentSearches extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Set for a picked place.
  TextColumn get placeId => text().nullable()();

  /// Set for a searched phrase.
  TextColumn get query => text().nullable()();

  TextColumn get label => text()();
  TextColumn get secondaryText => text().withDefault(const Constant(''))();

  /// UTC.
  DateTimeColumn get searchedAt => dateTime()();
}

/// PRD §7 SavedPlace. Kind and tone are stored by enum name.
@DataClassName('SavedPlaceRow')
@TableIndex.sql(
  // The database itself refuses a second Home or Work.
  'CREATE UNIQUE INDEX saved_places_one_home_one_work '
  "ON saved_places (kind) WHERE kind IN ('home', 'work')",
)
class SavedPlaces extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  TextColumn get kind => text()();
  TextColumn get tone => text()();
  TextColumn get placeId => text().nullable()();
  TextColumn get address => text().withDefault(const Constant(''))();
}
