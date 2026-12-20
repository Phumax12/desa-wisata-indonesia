import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/desa_data.dart';
import '../models/desa_wisata.dart';
import '../providers/recent_provider.dart';
import '../widgets/item_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openDetail(BuildContext context, DesaWisata desa) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(desa: desa),
      ),
    );
  }

  List<DesaWisata> _getVisitedVillages(List<String> recentIds) {
    final List<DesaWisata> visited = [];
    for (final id in recentIds) {
      for (final desa in desaList) {
        if (desa.id == id) {
          visited.add(desa);
          break;
        }
      }
    }
    return visited;
  }

  @override
  Widget build(BuildContext context) {
    final recentIds = context.watch<RecentProvider>().recentIds;
    final visited = _getVisitedVillages(recentIds);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Desa Wisata Indonesia'),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset('images/logo_desa_wisata.png'),
        ),
        centerTitle: false,
      ),
      body: desaList.isEmpty
          ? const Center(child: Text('Belum ada data desa wisata.'))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (visited.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      'Baru dilihat',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      scrollDirection: Axis.horizontal,
                      itemCount: visited.length,
                      itemBuilder: (context, index) {
                        final desa = visited[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ActionChip(
                            avatar: const Icon(Icons.history, size: 18),
                            label: Text(desa.name),
                            onPressed: () => _openDetail(context, desa),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: desaList.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.76,
                        ),
                    itemBuilder: (context, index) {
                      final desa = desaList[index];
                      return ItemCard(
                        desa: desa,
                        onTap: () => _openDetail(context, desa),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
