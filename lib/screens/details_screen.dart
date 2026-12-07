import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({required this.person, super.key});

  final Person person;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final _noteController = TextEditingController();
  bool _noteLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final saved = await context.read<FavouritesCubit>().noteFor(widget.person.uuid);
    if (!mounted || _noteLoaded) return;
    _noteController.text = saved ?? '';
    _noteLoaded = true;
  }

  Future<void> _saveNote() async {
    final note = _noteController.text.trim();
    await context.read<FavouritesCubit>().updateNote(widget.person.uuid, note);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note saved')),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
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
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'Note',
                hintText: 'Add a note about this person',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Save note',
                  icon: const Icon(Icons.check),
                  onPressed: _saveNote,
                ),
              ),
              onSubmitted: (_) => _saveNote(),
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
