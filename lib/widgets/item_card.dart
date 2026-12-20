import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/desa_wisata.dart';
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import 'village_image.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    required this.desa,
    required this.onTap,
    this.showHero = true,
    super.key,
  });

  final DesaWisata desa;
  final VoidCallback onTap;
  final bool showHero;

  Future<void> _toggleFavorite(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final favorites = context.read<FavoriteProvider>();

    if (!auth.isSignedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masuk untuk menyimpan desa favorit.')),
      );
      await Navigator.pushNamed(context, '/signin');
      if (!context.mounted || !auth.isSignedIn) return;
      await favorites.load(auth.currentUsername!);
    }

    await favorites.toggle(desa.id);
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(desa.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (showHero)
                    Hero(
                      tag: 'desa-${desa.id}',
                      child: VillageImage(asset: desa.imageAsset),
                    )
                  else
                    VillageImage(asset: desa.imageAsset),
                  if (desa.imageCaption != null)
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.68),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          desa.imageCaption!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Theme.of(context)
                          .colorScheme
                          .surface
                          .withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip:
                            isFavorite ? 'Hapus favorit' : 'Tambah favorit',
                        onPressed: () => _toggleFavorite(context),
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    desa.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${desa.regency}, ${desa.province}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
