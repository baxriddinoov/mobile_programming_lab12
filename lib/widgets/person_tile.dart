import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({required this.person, required this.onTap, super.key});

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesCubit>().state;
    final isFavourite =
        favourites is FavouritesLoaded && favourites.uuids.contains(person.uuid);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: ClipOval(
          child: Image.network(
            person.thumbnail,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.person),
          ),
        ),
      ),
      title: Text(
        person.fullName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: IconButton(
        tooltip: isFavourite ? 'Remove favourite' : 'Add favourite',
        icon: Icon(isFavourite ? Icons.star : Icons.star_border),
        color: isFavourite ? Colors.amber : null,
        onPressed: () => context.read<FavouritesCubit>().toggle(person),
      ),
    );
  }
}
