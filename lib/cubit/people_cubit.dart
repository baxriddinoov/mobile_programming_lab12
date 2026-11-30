import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message, {required this.seed});
  final String message;
  final String seed;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(
    this.people, {
    required this.seed,
    required this.page,
    required this.pageSize,
    required this.nationalities,
    this.loadingMore = false,
  });

  final List<Person> people;
  final String seed;
  final int page;
  final int pageSize;
  final List<String> nationalities;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;
  int _request = 0;

  Future<void> load({String? seed}) async {
    final request = ++_request;
    emit(const PeopleLoading());
    try {
      final actualSeed = seed ?? await _settings.getOrCreateSeed();
      final page = await _api.getPeople(
        seed: actualSeed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || request != _request) return;
      emit(PeopleLoaded(
        page.people,
        seed: actualSeed,
        page: page.page,
        pageSize: _settings.pageSize,
        nationalities: List.unmodifiable(_settings.nationalities),
      ));
    } on ApiException catch (error) {
      if (!isClosed && request == _request) {
        final previousSeed = seed ?? await _settings.getOrCreateSeed();
        emit(PeopleError(error.message, seed: previousSeed));
      }
    }
  }

  Future<void> refresh() async {
    final seed = DateTime.now().millisecondsSinceEpoch.toString();
    await _settings.setSeed(seed);
    await load(seed: seed);
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    final request = ++_request;
    emit(PeopleLoaded(
      current.people,
      seed: current.seed,
      page: current.page,
      pageSize: current.pageSize,
      nationalities: current.nationalities,
      loadingMore: true,
    ));
    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: current.pageSize,
        nats: current.nationalities,
      );
      if (isClosed || request != _request) return;
      emit(PeopleLoaded(
        [...current.people, ...next.people],
        seed: current.seed,
        page: next.page,
        pageSize: current.pageSize,
        nationalities: current.nationalities,
      ));
    } on ApiException {
      if (!isClosed && request == _request) {
        emit(PeopleLoaded(
          current.people,
          seed: current.seed,
          page: current.page,
          pageSize: current.pageSize,
          nationalities: current.nationalities,
        ));
      }
    }
  }
}
