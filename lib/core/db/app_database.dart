import 'package:ctrlgo/core/db/tables.dart';
import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// On-device data (PRD §7): saved places, collections, recents, offline
/// areas. Tests open it in memory with `NativeDatabase.memory()`.
///
/// Changing a table: bump [schemaVersion], add a step to `onUpgrade`, then
/// `dart run drift_dev schema dump lib/core/db/app_database.dart
/// drift_schemas/` and `dart run drift_dev schema generate drift_schemas/
/// test/core/db/generated/`, and extend `migration_test.dart`.
@DriftDatabase(tables: [RecentSearches, SavedPlaces])
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2: saved places (1.5).
      if (from < 2) {
        await m.createTable(savedPlaces);
        await m.createIndex(savedPlacesOneHomeOneWork);
      }
    },
  );
}
