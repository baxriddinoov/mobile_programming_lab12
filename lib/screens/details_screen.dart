import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({required this.person, super.key});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesCubit>().state;
    final isFavourite =
        favourites is FavouritesLoaded && favourites.uuids.contains(person.uuid);
    final db = context.read<FavouritesCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person details'),
        actions: [
          IconButton(
            tooltip: isFavourite ? 'Remove favourite' : 'Add favourite',
            icon: Icon(isFavourite ? Icons.star : Icons.star_border),
            onPressed: () => db.toggle(person),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 64,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: ClipOval(
                child: Image.network(
                  person.picture,
                  width: 128,
                  height: 128,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.person, size: 56),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 20),
          _DetailLine(icon: Icons.email, text: person.email),
          _DetailLine(icon: Icons.phone, text: person.phone),
          _DetailLine(
            icon: Icons.location_on,
            text: '${person.city}, ${person.country} ${person.postcode}',
          ),
          _DetailLine(
            icon: Icons.cake,
            text: '${person.birthday.toLocal().toString().split(' ').first} · ${person.age} years old',
          ),
          _DetailLine(
            icon: Icons.explore,
            text: '${person.latitude}, ${person.longitude}',
          ),
          if (isFavourite) ...[
            const Divider(height: 32),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Note',
                hintText: 'Add a note about this person',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (note) => db.updateNote(person.uuid, note),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(text),
    contentPadding: EdgeInsets.zero,
  );
}
