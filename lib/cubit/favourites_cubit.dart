import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.query = '',
  });

  final List<Person> people;
  final Set<String> uuids;
  final int count;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load({String? query}) async {
    if (query != null) _query = query;
    final people = _query.isEmpty
        ? await _db.all()
        : await _db.search(_query);
    final allPeople = await _db.all();
    if (!isClosed) {
      emit(FavouritesLoaded(
        people: List.unmodifiable(people),
        uuids: allPeople.map((person) => person.uuid).toSet(),
        count: await _db.count(),
        query: _query,
      ));
    }
  }

  Future<void> search(String query) => load(query: query);

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
  }

  Future<String?> noteFor(String uuid) => _db.noteFor(uuid);
}
