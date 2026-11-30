import 'package:ctrlgo/core/db/app_database.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('v1 upgrades to v2 with the same schema as a new database', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    await verifier.migrateAndValidate(db, 2);
    await db.close();
  });

  test('v1 recent searches survive the upgrade', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO recent_searches (place_id, label, searched_at) '
      "VALUES ('p1', 'Suria KLCC', '2026-11-26T09:41:00.000Z')",
    );
    final db = AppDatabase(schema.newConnection());

    final rows = await db.select(db.recentSearches).get();
    expect(rows.single.label, 'Suria KLCC');
    expect(await db.select(db.savedPlaces).get(), isEmpty);
    await db.close();
  });
}
