import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/filter_options.dart';
import '../models/desa_wisata.dart';
import '../providers/search_filter_provider.dart';
import '../widgets/item_card.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      context.read<SearchFilterProvider>().setKeyword(value);
    });
    setState(() {});
  }

  void _reset(SearchFilterProvider filters) {
    _debounce?.cancel();
    _controller.clear();
    filters.reset();
    setState(() {});
  }

  void _openDetail(BuildContext context, DesaWisata desa) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(desa: desa),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = context.watch<SearchFilterProvider>();
    final results = filters.filteredDesa;

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Desa Wisata')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _controller,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Nama, wilayah, atraksi, budaya',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _controller.clear();
                          filters.setKeyword('');
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              initialValue: filters.selectedProvince,
              decoration: const InputDecoration(labelText: 'Provinsi'),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('Semua provinsi'),
                ),
                for (final province in provinceOptions)
                  DropdownMenuItem(
                    value: province,
                    child: Text(province),
                  ),
              ],
              onChanged: filters.setProvince,
            ),
          ),
          SizedBox(
            height: 54,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final type in attractionTypeOptions)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(type),
                      selected: filters.selectedTypes.contains(type),
                      onSelected: (_) => filters.toggleType(type),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: Text('${results.length} desa ditemukan')),
                DropdownButton<String>(
                  value: filters.sortBy,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(
                      value: 'Nama A–Z',
                      child: Text('Nama A–Z'),
                    ),
                    DropdownMenuItem(
                      value: 'Provinsi',
                      child: Text('Provinsi'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      filters.setSortBy(value);
                    }
                  },
                ),
                TextButton(
                  onPressed: () => _reset(filters),
                  child: const Text('Reset filter'),
                ),
              ],
            ),
          ),
          if (filters.selectedProvince != null ||
              filters.selectedTypes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Wrap(
                spacing: 6,
                children: [
                  if (filters.selectedProvince != null)
                    InputChip(
                      label: Text(filters.selectedProvince!),
                      onDeleted: () => filters.setProvince(null),
                    ),
                  for (final type in filters.selectedTypes)
                    InputChip(
                      label: Text(type),
                      onDeleted: () => filters.toggleType(type),
                    ),
                ],
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? const _EmptySearch()
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: results.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.76,
                        ),
                    itemBuilder: (context, index) {
                      final desa = results[index];
                      return ItemCard(
                        desa: desa,
                        showHero: false,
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

class _EmptySearch extends StatelessWidget {
  const _EmptySearch();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 52,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Desa tidak ditemukan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Text('Coba ubah kata kunci atau reset filter.'),
          ],
        ),
      ),
    );
  }
}
