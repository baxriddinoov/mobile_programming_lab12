import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _person(String uuid, String firstName) => Person(
  uuid: uuid,
  firstName: firstName,
  lastName: 'Person',
  email: '$uuid@example.test',
  phone: '123',
  city: 'Town',
  country: 'Country',
  postcode: '123',
  nat: 'US',
  age: 30,
  thumbnail: 'thumb',
  picture: 'picture',
  birthday: DateTime.utc(1996),
  latitude: 1.0,
  longitude: 2.0,
  idValue: null,
);

void main() {
  late FavouritesDb db;
  setUpAll(sqfliteFfiInit);
  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  test('all returns newest first and duplicate adds replace rows', () async {
    await db.add(_person('one', 'First'), savedAt: 1);
    await db.add(_person('two', 'Second'), savedAt: 2);
    await db.add(_person('one', 'First'), savedAt: 3);

    expect((await db.all()).map((person) => person.uuid), ['one', 'two']);
    expect(await db.count(), 2);
  });

  test('removing a favourite updates isFavourite', () async {
    await db.add(_person('one', 'First'));
    expect(await db.isFavourite('one'), isTrue);

    await db.remove('one');

    expect(await db.isFavourite('one'), isFalse);
  });

  test('search uses a bound query and notes persist', () async {
    await db.add(_person('one', "O'Brien"));

    expect((await db.search("O'Brien")).single.fullName, "O'Brien Person");
    await db.updateNote('one', 'Met at school');
    expect(await db.noteFor('one'), 'Met at school');
  });

  test('version 1 rows survive the version 2 migration', () async {
    final directory = await Directory.systemTemp.createTemp('people_book_test_');
    final path = p.join(directory.path, 'legacy.db');
    final oldDb = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE favourites (
              uuid TEXT PRIMARY KEY,
              first_name TEXT NOT NULL,
              last_name TEXT NOT NULL,
              email TEXT NOT NULL,
              phone TEXT NOT NULL,
              city TEXT NOT NULL,
              country TEXT NOT NULL,
              postcode TEXT NOT NULL,
              nat TEXT NOT NULL,
              age INTEGER NOT NULL,
              thumbnail TEXT NOT NULL,
              picture TEXT NOT NULL,
              saved_at INTEGER NOT NULL
            )
          ''');
          await database.insert('favourites', {
            'uuid': 'legacy',
            'first_name': 'Legacy',
            'last_name': 'Person',
            'email': 'legacy@example.test',
            'phone': '123',
            'city': 'Town',
            'country': 'Country',
            'postcode': '123',
            'nat': 'US',
            'age': 30,
            'thumbnail': 'thumb',
            'picture': 'picture',
            'saved_at': 1,
          });
        },
      ),
    );
    await oldDb.close();

    final upgraded = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    try {
      expect(await upgraded.count(), 1);
      expect((await upgraded.all()).single.uuid, 'legacy');
      expect(await upgraded.noteFor('legacy'), isNull);
    } finally {
      await upgraded.close();
      await directory.delete(recursive: true);
    }
  });
}
