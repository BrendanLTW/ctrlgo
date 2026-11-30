import 'package:ctrlgo/core/db/app_database.dart';
import 'package:ctrlgo/features/saved/data/drift_saved_place_repository.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

SavedPlace _place(String name, {PlaceKind kind = PlaceKind.favourite}) =>
    SavedPlace(name: name, lat: 3.1, lng: 101.6, kind: kind);

void main() {
  late AppDatabase db;
  late DriftSavedPlaceRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftSavedPlaceRepository(db);
  });
  tearDown(() => db.close());

  Future<List<(String, PlaceKind)>> all() async => [
    for (final p in await repo.watchAll().first) (p.name, p.kind),
  ];

  group('one Home, one Work', () {
    test('a new Home turns the old one into a favourite', () async {
      await repo.save(_place('TTDI flat', kind: PlaceKind.home));
      await repo.save(_place('Bangsar condo', kind: PlaceKind.home));

      expect(await all(), [
        ('Bangsar condo', PlaceKind.home),
        ('TTDI flat', PlaceKind.favourite),
      ]);
    });

    test('making a favourite the Home demotes the old Home', () async {
      await repo.save(_place('TTDI flat', kind: PlaceKind.home));
      final id = await repo.save(_place('Mum’s house'));
      await repo.save((await repo.get(id))!.copyWith(kind: PlaceKind.home));

      expect(await all(), [
        ('Mum’s house', PlaceKind.home),
        ('TTDI flat', PlaceKind.favourite),
      ]);
    });

    test('re-saving the Home keeps it the Home', () async {
      final id = await repo.save(_place('TTDI flat', kind: PlaceKind.home));
      await repo.save((await repo.get(id))!.copyWith(name: 'Home sweet'));

      expect(await all(), [('Home sweet', PlaceKind.home)]);
    });

    test('Home and Work are separate', () async {
      await repo.save(_place('TTDI flat', kind: PlaceKind.home));
      await repo.save(_place('Menara Maxis', kind: PlaceKind.work));

      expect(await all(), [
        ('TTDI flat', PlaceKind.home),
        ('Menara Maxis', PlaceKind.work),
      ]);
    });

    test('the database itself refuses a second Home', () async {
      await repo.save(_place('TTDI flat', kind: PlaceKind.home));

      expect(
        db
            .into(db.savedPlaces)
            .insert(
              SavedPlacesCompanion.insert(
                name: 'Sneaky',
                lat: 0,
                lng: 0,
                kind: 'home',
                tone: 'pink',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('delete with Undo', () {
    test('restore brings back the same id and fields', () async {
      final id = await repo.save(
        const SavedPlace(
          name: 'Suria KLCC',
          lat: 3.158,
          lng: 101.712,
          tone: PlaceTone.blue,
          placeId: 'ChIJ-suria',
          address: 'Jalan Ampang',
        ),
      );
      final deleted = await repo.delete(id);
      expect(await repo.get(id), isNull);

      await repo.restore(deleted!);

      final back = await repo.get(id);
      expect(back, deleted);
      expect(back!.id, id);
    });

    test('a later insert does not take the deleted id', () async {
      final id = await repo.save(_place('A'));
      final deleted = await repo.delete(id);
      final other = await repo.save(_place('B'));
      await repo.restore(deleted!);

      expect(other, isNot(id));
      expect((await repo.get(id))!.name, 'A');
    });

    test('restoring a Home after a new Home was set keeps one Home', () async {
      final id = await repo.save(_place('Old', kind: PlaceKind.home));
      final deleted = await repo.delete(id);
      await repo.save(_place('New', kind: PlaceKind.home));
      await repo.restore(deleted!);

      expect(await all(), [
        ('Old', PlaceKind.home),
        ('New', PlaceKind.favourite),
      ]);
    });

    test('deleting a missing id returns null', () async {
      expect(await repo.delete(99), isNull);
    });
  });

  test('lists Home, Work, then the rest by name', () async {
    await repo.save(_place('zoo negara'));
    await repo.save(_place('Menara Maxis', kind: PlaceKind.work));
    await repo.save(_place('Aquaria'));
    await repo.save(_place('TTDI flat', kind: PlaceKind.home));

    expect((await all()).map((e) => e.$1), [
      'TTDI flat',
      'Menara Maxis',
      'Aquaria',
      'zoo negara',
    ]);
  });

  test('trims the name', () async {
    final id = await repo.save(_place('  Suria KLCC '));
    expect((await repo.get(id))!.name, 'Suria KLCC');
  });
}
