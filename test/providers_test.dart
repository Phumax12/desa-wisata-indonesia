import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:desa_wisata_indonesia/data/desa_data.dart';
import 'package:desa_wisata_indonesia/providers/favorite_provider.dart';
import 'package:desa_wisata_indonesia/providers/notes_provider.dart';
import 'package:desa_wisata_indonesia/providers/search_filter_provider.dart';
import 'package:desa_wisata_indonesia/utils/crypto_helper.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'catalog contains ten villages with unique IDs and complete content',
    () {
      expect(desaList, hasLength(10));
      expect(desaList.map((desa) => desa.id).toSet(), hasLength(10));
      expect(
        desaList.map((desa) => desa.province).toSet().length,
        greaterThanOrEqualTo(4),
      );
      for (final desa in desaList) {
        expect(File(desa.imageAsset).existsSync(), isTrue, reason: desa.id);
        expect(desa.location, isNotEmpty);
        expect(desa.attractions, isNotEmpty);
        expect(desa.cultures, isNotEmpty);
        expect(desa.activities, isNotEmpty);
        expect(desa.facilities, isNotEmpty);
      }
    },
  );

  group('SearchFilterProvider', () {
    test('searches village names and region case-insensitively', () {
      final filters = SearchFilterProvider()..setKeyword('bali');
      expect(filters.filteredDesa.map((desa) => desa.id), ['penglipuran']);
      filters.setKeyword('manggarai');
      expect(filters.filteredDesa.map((desa) => desa.id), ['wae-rebo']);
    });

    test('combines province and attraction type filters', () {
      final filters = SearchFilterProvider()
        ..setProvince('DI Yogyakarta')
        ..toggleType('Kuliner');
      expect(filters.filteredDesa.map((desa) => desa.id), ['pulesari']);
      filters.toggleType('Alam');
      expect(
        filters.filteredDesa.map((desa) => desa.id),
        containsAll(['nglanggeran', 'pulesari']),
      );
      filters.reset();
      expect(filters.filteredDesa, hasLength(10));
    });
  });

  group('FavoriteProvider', () {
    test('persists favorites separately for each account', () async {
      final favorites = FavoriteProvider();
      await favorites.load('wisatawan');
      await favorites.toggle('penglipuran');
      await favorites.load('budaya');
      expect(favorites.isFavorite('penglipuran'), isFalse);
      await favorites.toggle('sade');

      final restored = FavoriteProvider();
      await restored.load('wisatawan');
      expect(restored.isFavorite('penglipuran'), isTrue);
      expect(restored.isFavorite('sade'), isFalse);
      restored.clearAll();
      final otherAccount = FavoriteProvider();
      await otherAccount.load('budaya');
      expect(otherAccount.isFavorite('sade'), isTrue);
    });
  });

  group('NotesProvider', () {
    test('creates, updates, deletes, and persists notes per account', () async {
      final notes = NotesProvider();
      await notes.load('planner');
      await notes.saveNote('wae-rebo', 'Rencana awal');
      await notes.saveNote('wae-rebo', 'Bawa perlengkapan trekking');
      expect(notes.getNote('wae-rebo')!.text, 'Bawa perlengkapan trekking');

      final restored = NotesProvider();
      await restored.load('planner');
      expect(restored.getNote('wae-rebo')!.text, 'Bawa perlengkapan trekking');
      await restored.load('budaya');
      expect(restored.getNote('wae-rebo'), isNull);
      await restored.load('planner');
      await restored.deleteNote('wae-rebo');
      expect(restored.getNote('wae-rebo'), isNull);
      await restored.load('planner');
      expect(restored.getNote('wae-rebo'), isNull);
    });
  });

  group('CryptoHelper', () {
    test('hashes credentials and verifies login', () async {
      expect(
        await CryptoHelper.registerUser(
          fullname: 'Pengguna Tes',
          username: 'testuser',
          password: 'KataSandi123',
        ),
        isTrue,
      );
      final stored = await CryptoHelper.findUser('TESTUSER');
      expect(stored, isNotNull);
      expect(stored!.containsKey('password'), isFalse);
      expect(stored.containsKey('passwordHash'), isTrue);
      expect(
        await CryptoHelper.verifyLogin('testuser', 'KataSandi123'),
        isTrue,
      );
      expect(await CryptoHelper.verifyLogin('testuser', 'salah'), isFalse);
      await CryptoHelper.updateName('testuser', 'Nama Baru');
      expect(
        (await CryptoHelper.findUser('testuser'))!['fullname'],
        'Nama Baru',
      );
      expect(
        await CryptoHelper.registerUser(
          fullname: 'Nama Lain',
          username: 'TESTUSER',
          password: 'password-lain',
        ),
        isFalse,
      );
    });

    test('seeds demo accounts once without replacing user records', () async {
      await CryptoHelper.registerUser(
        fullname: 'Nama Pilihan',
        username: 'wisatawan',
        password: 'PasswordPersonal',
      );
      await CryptoHelper.seedDemoUsers();
      await CryptoHelper.seedDemoUsers();

      expect(
        await CryptoHelper.verifyLogin('wisatawan', 'PasswordPersonal'),
        isTrue,
      );
      expect(await CryptoHelper.verifyLogin('wisatawan', 'Wisata123'), isFalse);
      expect(await CryptoHelper.verifyLogin('budaya', 'Budaya123'), isTrue);
      expect(await CryptoHelper.verifyLogin('planner', 'Planner123'), isTrue);
    });
  });
}
