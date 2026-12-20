import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/desa_data.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/item_card.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final favorites = context.watch<FavoriteProvider>();
    final notes = context.watch<NotesProvider>();

    final villages = desaList
        .where((desa) => favorites.isFavorite(desa.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: !auth.isSignedIn
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite_border, size: 52),
                    const SizedBox(height: 12),
                    const Text(
                      'Masuk untuk menyimpan dan melihat desa favorit.',
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/signin');
                      },
                      child: const Text('Masuk'),
                    ),
                  ],
                ),
              ),
            )
          : villages.isEmpty
          ? const Center(child: Text('Belum ada desa favorit'))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: villages.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.76,
              ),
              itemBuilder: (context, index) {
                final desa = villages[index];
                final hasNote = notes.getNote(desa.id) != null;

                return Stack(
                  children: [
                    Positioned.fill(
                      child: ItemCard(
                        desa: desa,
                        showHero: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(desa: desa),
                            ),
                          );
                        },
                      ),
                    ),
                    if (hasNote)
                      const Positioned(
                        left: 18,
                        top: 18,
                        child: Tooltip(
                          message: 'Ada catatan',
                          child: CircleAvatar(
                            radius: 16,
                            child: Icon(Icons.sticky_note_2_outlined, size: 18),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}
