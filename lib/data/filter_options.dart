import 'desa_data.dart';

final List<String> provinceOptions =
    desaList.map((desa) => desa.province).toSet().toList()..sort();

const List<String> attractionTypeOptions = [
  'Alam',
  'Budaya',
  'Kuliner',
  'Edukasi',
  'Petualangan',
];
