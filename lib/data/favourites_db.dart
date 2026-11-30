import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class FavouritesDb {
  FavouritesDb(this._db);

  final Database _db;
  static const _table = 'favourites';

  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final dbFactory = factory ?? databaseFactory;
    final db = await dbFactory.openDatabase(
      path ?? join(await dbFactory.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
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
              birthday TEXT NOT NULL,
              latitude REAL NOT NULL,
              longitude REAL NOT NULL,
              id_value TEXT,
              note TEXT,
              saved_at INTEGER NOT NULL
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute(
              "ALTER TABLE $_table ADD COLUMN birthday TEXT NOT NULL DEFAULT '1970-01-01T00:00:00.000'",
            );
            await db.execute(
              'ALTER TABLE $_table ADD COLUMN latitude REAL NOT NULL DEFAULT 0',
            );
            await db.execute(
              'ALTER TABLE $_table ADD COLUMN longitude REAL NOT NULL DEFAULT 0',
            );
            await db.execute('ALTER TABLE $_table ADD COLUMN id_value TEXT');
            await db.execute('ALTER TABLE $_table ADD COLUMN note TEXT');
          }
        },
      ),
    );
    return FavouritesDb(db);
  }

  Future<void> add(Person person, {int? savedAt}) => _db.insert(
    _table,
    {
      ...person.toMap(),
      'saved_at': savedAt ?? DateTime.now().millisecondsSinceEpoch,
    },
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(Person.fromMap).toList();
  }

  Future<List<Person>> search(String text) async {
    final query = '%$text%';
    final rows = await _db.query(
      _table,
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [query, query],
      orderBy: 'saved_at DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<bool> isFavourite(String uuid) async =>
      Sqflite.firstIntValue(await _db.rawQuery(
        'SELECT COUNT(*) FROM $_table WHERE uuid = ?',
        [uuid],
      ))! > 0;

  Future<int> count() async =>
      Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM $_table'))!;

  Future<void> remove(String uuid) =>
      _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  Future<void> updateNote(String uuid, String note) => _db.update(
    _table,
    {'note': note},
    where: 'uuid = ?',
    whereArgs: [uuid],
  );

  Future<String?> noteFor(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['note'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['note'] as String?;
  }

  Future<void> close() => _db.close();
}
