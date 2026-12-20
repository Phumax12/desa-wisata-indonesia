import 'package:flutter/foundation.dart';

import '../data/desa_data.dart';
import '../models/desa_wisata.dart';

class SearchFilterProvider extends ChangeNotifier {
  String keyword = '';
  String? selectedProvince;
  final Set<String> selectedTypes = {};
  String sortBy = 'Nama A–Z';

  List<DesaWisata> get filteredDesa {
    final query = keyword.trim().toLowerCase();
    final results = desaList.where((desa) {
      final matchesText =
          query.isEmpty ||
          <String>[
            desa.name,
            desa.province,
            desa.regency,
            desa.location,
            ...desa.attractions,
            ...desa.cultures,
          ].any((value) => value.toLowerCase().contains(query));
      final matchesProvince =
          selectedProvince == null || desa.province == selectedProvince;
      final matchesTypes =
          selectedTypes.isEmpty ||
          selectedTypes.any(desa.attractionTypes.contains);
      return matchesText && matchesProvince && matchesTypes;
    }).toList();
    if (sortBy == 'Provinsi') {
      results.sort((a, b) {
        final byProvince = a.province.compareTo(b.province);
        return byProvince == 0 ? a.name.compareTo(b.name) : byProvince;
      });
    } else {
      results.sort((a, b) => a.name.compareTo(b.name));
    }
    return results;
  }

  void setKeyword(String value) {
    keyword = value;
    notifyListeners();
  }

  void setProvince(String? province) {
    selectedProvince = province;
    notifyListeners();
  }

  void toggleType(String type) {
    if (!selectedTypes.add(type)) selectedTypes.remove(type);
    notifyListeners();
  }

  void setSortBy(String value) {
    sortBy = value;
    notifyListeners();
  }

  void reset() {
    keyword = '';
    selectedProvince = null;
    selectedTypes.clear();
    sortBy = 'Nama A–Z';
    notifyListeners();
  }
}
