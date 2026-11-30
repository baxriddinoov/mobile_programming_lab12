import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PeopleCubit>().load();
      context.read<FavouritesCubit>().load();
    });
  }

  @override
  Widget build(BuildContext context) => BlocListener<SettingsCubit, Settings>(
    listener: (context, settings) {
      context.read<PeopleCubit>().load();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(['People', 'Favourites', 'Settings'][_tab]),
      ),
      body: IndexedStack(
        index: _tab,
        children: const [
          _PeopleScreen(),
          _FavouritesScreen(),
          _SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'People'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Favourites'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    ),
  );
}

class _PeopleScreen extends StatelessWidget {
  const _PeopleScreen();

  @override
  Widget build(BuildContext context) => BlocBuilder<PeopleCubit, PeopleState>(
    builder: (context, state) {
      if (state is PeopleLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (state is PeopleError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.read<PeopleCubit>().load(seed: state.seed),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      final loaded = state as PeopleLoaded;
      return RefreshIndicator(
        onRefresh: context.read<PeopleCubit>().refresh,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: loaded.people.length + 1,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, index) {
            if (index == loaded.people.length) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(
                  onPressed: loaded.loadingMore
                      ? null
                      : context.read<PeopleCubit>().loadMore,
                  child: loaded.loadingMore
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text('Load more (${loaded.people.length} shown)'),
                ),
              );
            }
            final person = loaded.people[index];
            return PersonTile(
              person: person,
              onTap: () => _openDetails(context, person),
            );
          },
        ),
      );
    },
  );
}

class _FavouritesScreen extends StatefulWidget {
  const _FavouritesScreen();

  @override
  State<_FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<_FavouritesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) {
          if (state is FavouritesLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final loaded = state as FavouritesLoaded;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search favourites',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<FavouritesCubit>().search('');
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: context.read<FavouritesCubit>().search,
                ),
              ),
              Text('${loaded.count} favourite${loaded.count == 1 ? '' : 's'}'),
              Expanded(
                child: loaded.people.isEmpty
                    ? const Center(child: Text('No favourites found'))
                    : ListView.builder(
                        itemCount: loaded.people.length,
                        itemBuilder: (context, index) {
                          final person = loaded.people[index];
                          return Dismissible(
                            key: ValueKey(person.uuid),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(context).colorScheme.error,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) => context
                                .read<FavouritesCubit>()
                                .remove(person.uuid),
                            child: Column(
                              children: [
                                PersonTile(
                                  person: person,
                                  onTap: () => _openDetails(context, person),
                                ),
                                FutureBuilder<String?>(
                                  future: context
                                      .read<FavouritesCubit>()
                                      .noteFor(person.uuid),
                                  builder: (context, snapshot) {
                                    if (snapshot.data?.isEmpty ?? true) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
                                      child: Text(snapshot.data!),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      );
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  static const _nationalities = {
    'AU': 'Australia',
    'BR': 'Brazil',
    'CA': 'Canada',
    'CH': 'Switzerland',
    'DE': 'Germany',
    'DK': 'Denmark',
    'ES': 'Spain',
    'FI': 'Finland',
    'FR': 'France',
    'GB': 'United Kingdom',
    'IE': 'Ireland',
    'IN': 'India',
    'IR': 'Iran',
    'MX': 'Mexico',
    'NL': 'Netherlands',
    'NO': 'Norway',
    'NZ': 'New Zealand',
    'RS': 'Serbia',
    'TR': 'Turkey',
    'UA': 'Ukraine',
    'US': 'United States',
  };

  @override
  Widget build(BuildContext context) => BlocBuilder<SettingsCubit, Settings>(
    builder: (context, settings) => ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        SwitchListTile(
          title: const Text('Dark mode'),
          value: settings.darkMode,
          onChanged: context.read<SettingsCubit>().setDarkMode,
        ),
        const ListTile(
          title: Text('People per page'),
          subtitle: Text('Choose how many people to load at a time'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 10, label: Text('10')),
              ButtonSegment(value: 20, label: Text('20')),
              ButtonSegment(value: 50, label: Text('50')),
            ],
            selected: {settings.pageSize},
            onSelectionChanged: (value) =>
                context.read<SettingsCubit>().setPageSize(value.first),
          ),
        ),
        const ListTile(
          title: Text('Nationalities'),
          subtitle: Text('No selection includes all nationalities'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8,
            children: _nationalities.entries
                .map(
                  (entry) => FilterChip(
                    label: Text(entry.key),
                    tooltip: entry.value,
                    selected: settings.nationalities.contains(entry.key),
                    onSelected: (_) => context
                        .read<SettingsCubit>()
                        .toggleNationality(entry.key),
                  ),
                )
                .toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: context.read<SettingsCubit>().reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset settings'),
          ),
        ),
      ],
    ),
  );
}

Future<void> _openDetails(BuildContext context, Person person) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DetailsScreen(person: person),
    ),
  );
  if (context.mounted) context.read<FavouritesCubit>().load();
}
