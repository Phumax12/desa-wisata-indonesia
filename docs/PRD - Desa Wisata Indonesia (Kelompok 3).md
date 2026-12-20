# Product Requirements Document (PRD)

## Aplikasi Desa Wisata Indonesia

**Kelompok 3** · Mata Kuliah Pemrograman Aplikasi Bergerak (PAB) **Versi:** 1.0 (Draft) · **Tanggal:** 16 Desember 2026

**Anggota:**

1. M Hafizh Muhyiddin (2428240127)
2. M Raihan Al Lutfi (2428240156)
3. M Mario Al Zaky (2428240157)
4. M Ikbal Pratama (2428240135)
5. FX Paber Bambang Silalahi (2428240123)

---

## 1. Ringkasan Produk

**Desa Wisata Indonesia** adalah aplikasi mobile (Flutter) yang mengenalkan desa wisata di Indonesia kepada pengguna. Aplikasi menampilkan potensi wisata, budaya dan tradisi, aktivitas yang dapat dilakukan, serta fasilitas yang tersedia di tiap desa. Pengguna dapat mencari, memfilter, melihat detail, menyimpan desa favorit, dan membuat catatan pribadi, semuanya tersimpan secara lokal di perangkat.

**Basis kode referensi:** proyek Flutter `wisata_candi` (aplikasi katalog Candi dengan 4 tab, autentikasi lokal terenkripsi, dan favorit). Arsitektur dan pola kodenya dipakai ulang, sedangkan domain datanya diganti dari *Candi* menjadi *Desa Wisata*.

## 2. Latar Belakang dan Masalah

- Banyak desa wisata di Indonesia punya potensi besar, tetapi informasinya tersebar dan sulit ditemukan wisatawan.
- Wisatawan sulit membandingkan desa berdasarkan wilayah, jenis atraksi, atau fasilitas.
- Belum ada cara sederhana untuk menyimpan daftar desa yang ingin dikunjungi beserta catatan pribadi.

## 3. Tujuan dan Metrik Keberhasilan

### Tujuan

1. Menyajikan katalog desa wisata yang informatif, rapi, dan mudah dijelajahi.
2. Mempermudah pencarian dan penyaringan desa berdasarkan wilayah dan jenis atraksi.
3. Menyediakan penyimpanan lokal untuk favorit dan catatan pengguna.
4. Memenuhi kriteria tugas mata kuliah: daftar data, detail, pencarian, filter, favorit lokal, dan input pengguna.

### Metrik Keberhasilan

| Metrik | Target |
| --- | --- |
| Jumlah desa pada data awal | Minimal 10 desa dari minimal 4 provinsi |
| Kelengkapan data tiap desa | 100% field wajib terisi (nama, foto, lokasi, atraksi, budaya, aktivitas, fasilitas) |
| Waktu menemukan desa lewat pencarian | Kurang dari 10 detik |
| Favorit dan catatan tetap ada setelah aplikasi ditutup | 100% |
| Aplikasi berjalan tanpa crash pada alur utama | 0 crash saat uji manual |

## 4. Target Pengguna

| Persona | Deskripsi | Kebutuhan Utama |
| --- | --- | --- |
| Wisatawan domestik | Usia 18–40, mencari destinasi liburan alternatif | Menemukan desa menarik, melihat aktivitas dan fasilitas |
| Pecinta budaya | Tertarik tradisi dan kesenian lokal | Informasi budaya dan tradisi tiap desa |
| Perencana perjalanan | Menyusun daftar kunjungan | Favorit dan catatan pribadi per desa |

## 5. Ruang Lingkup

### Dalam Lingkup (In Scope)

- Katalog desa wisata dengan data lokal (statis di dalam aplikasi).
- Pencarian, filter, halaman detail, favorit, dan catatan pengguna.
- Autentikasi lokal (sign up, sign in, sign out) dan profil sederhana.
- Penyimpanan lokal menggunakan `shared_preferences`.

### Di Luar Lingkup (Out of Scope)

- Backend atau server, database cloud, dan sinkronisasi antarperangkat.
- Pemesanan, pembayaran, atau reservasi homestay.
- Peta interaktif dan navigasi real-time (opsional pada pengembangan lanjutan).
- Ulasan atau rating dari pengguna lain.

## 6. Analisis Kode Referensi (Kondisi Saat Ini)

Berikut hasil pemeriksaan proyek `wisata_candi` yang menjadi acuan.

### 6.1 Teknologi

| Komponen | Detail |
| --- | --- |
| Framework | Flutter (Dart SDK ^3.13.1), Material 3, tema deep purple |
| State management | `provider` (`ChangeNotifier`) |
| Penyimpanan lokal | `shared_preferences` |
| Keamanan data akun | `encrypt` (AES-256 dengan key dan IV acak) |
| Media | `cached_network_image` (galeri), `image_picker` (foto profil) |
| Platform | Android, Web, Windows, Linux, macOS |

### 6.2 Struktur Proyek

```
lib/
├── main.dart                 # Entry point, MultiProvider, routes, bottom nav (4 tab)
├── models/candi.dart         # Model data
├── data/candi_data.dart      # Data statis (10 candi)
├── providers/
│   ├── auth_provider.dart    # Status login, profil
│   └── favorite_provider.dart# Daftar favorit (Set nama)
├── utils/crypto_helper.dart  # Enkripsi/dekripsi data akun
├── screens/                  # home, search, detail, favorite, profile, sign_in, sign_up
└── widgets/item_card.dart    # Kartu item (grid) dengan Hero animation
```

### 6.3 Fitur yang Sudah Ada

| Fitur | Kondisi | Keterangan |
| --- | --- | --- |
| Daftar data di beranda | Ada | `GridView` 2 kolom memakai `ItemCard` |
| Halaman detail | Ada | Gambar utama (Hero), lokasi, tahun dibangun, tipe, deskripsi, galeri jaringan dengan zoom |
| Pencarian | Ada | Filter berdasarkan nama dan lokasi |
| Favorit lokal | Ada | Disimpan di `shared_preferences`, wajib sign in |
| Sign up dan sign in | Ada | Data dienkripsi AES, validasi kata sandi minimal 8 karakter |
| Profil | Ada | Ubah nama, foto profil (galeri/kamera), jumlah favorit |
| Filter kategori atau wilayah | **Belum ada** | Hanya pencarian teks |
| Catatan pengguna | **Belum ada** | Perlu ditambahkan |
| Data atraksi, budaya, aktivitas, fasilitas | **Belum ada** | Model hanya punya `name, location, description, built, type, imageAsset, imageUrls` |

### 6.4 Catatan Teknis yang Perlu Diperbaiki

1. **Field `isFavorite` pada model tidak dipakai.** Status favorit sebenarnya disimpan di `FavoriteProvider` (Set nama). Field ini sebaiknya dihapus agar tidak membingungkan.
2. **Favorit memakai nama sebagai ID.** Rawan bentrok bila ada nama ganda atau nama diubah. Ganti dengan `id` unik.
3. **Favorit tidak dipisah per akun.** Kunci `favorites` bersifat global di perangkat. Disarankan kunci per pengguna, misalnya `favorites_<username>`.
4. **Key dan IV enkripsi disimpan di tempat yang sama dengan data terenkripsi** (`shared_preferences`). Ini hanya pengaburan, bukan keamanan kuat. Disarankan memakai `flutter_secure_storage` untuk key, dan menyimpan hash kata sandi (bukan kata sandi yang bisa didekripsi).
5. **Satu akun saja per perangkat.** Sign up kedua menimpa data pertama.
6. **Pencarian membangun ulang daftar di `onChanged` tanpa debounce** dan tidak mencakup atribut lain (atraksi, budaya).
7. **Tab Favorit dan Profil tidak punya `AppBar` konsisten**, dan tab tidak mempertahankan state (gunakan `IndexedStack`).
8. **Gambar galeri bergantung pada URL eksternal.** Perlu penanganan offline dan sebaiknya ada aset lokal cadangan.
9. **Komentar `TODO` dari modul praktikum masih tersisa** di `item_card.dart` dan perlu dibersihkan.
10. **`README.md` masih bawaan Flutter.** Perlu diganti dengan dokumentasi proyek.

## 7. Kebutuhan Fungsional

Prioritas: **P0** = wajib (inti tugas), **P1** = penting, **P2** = tambahan.

### FR-1 Daftar Desa Wisata (P0)

- Beranda menampilkan daftar desa dalam grid dua kolom: foto, nama desa, dan wilayah atau jenis atraksi utama.
- Mengetuk kartu membuka halaman detail dengan animasi Hero.
- Menampilkan status kosong jika tidak ada data.

### FR-2 Halaman Detail (P0)

Halaman detail menampilkan:

- Foto utama dan galeri foto (zoom dengan ketuk).
- Nama desa, lokasi (desa, kabupaten, provinsi).
- Deskripsi singkat dan informasi pendukung (misalnya waktu terbaik berkunjung, cara menuju lokasi).
- Daftar **atraksi wisata**.
- **Budaya atau tradisi** setempat.
- **Aktivitas** yang dapat dilakukan.
- **Fasilitas** yang tersedia (homestay, toilet, parkir, pemandu, dan sebagainya) dengan ikon.
- Tombol favorit dan bagian catatan pengguna.

### FR-3 Pencarian (P0)

- Kolom pencarian real-time berdasarkan nama desa, wilayah (kabupaten/provinsi), dan atribut relevan (nama atraksi, budaya).
- Tombol hapus teks dan tampilan hasil kosong yang jelas ("Desa tidak ditemukan").

### FR-4 Filter (P0)

- Filter berdasarkan **wilayah (provinsi)** dan **jenis atraksi** (misalnya alam, budaya, kuliner, edukasi, petualangan).
- Filter dapat dikombinasikan dengan pencarian teks.
- Menampilkan chip filter aktif, tombol reset, dan jumlah hasil.

### FR-5 Favorit / Bookmark Lokal (P0)

- Pengguna dapat menambah atau menghapus favorit dari kartu maupun halaman detail.
- Tab Favorit menampilkan semua desa tersimpan dan tetap ada setelah aplikasi ditutup.
- Favorit disimpan per akun pengguna di `shared_preferences`.

### FR-6 Catatan Pengguna (P1)

- Pengguna dapat menulis, mengubah, dan menghapus catatan pada tiap desa (misalnya rencana kunjungan, budget, atau hal yang ingin dicoba).
- Catatan disimpan lokal dengan penanda waktu dan ditampilkan di halaman detail.
- Tab Favorit menampilkan indikator desa yang sudah punya catatan.

### FR-7 Autentikasi dan Profil (P1)

Diwarisi dari kode referensi:

- Sign up (nama, username, kata sandi minimal 8 karakter) dan sign in dengan data terenkripsi lokal.
- Pengguna yang belum sign in dapat menjelajah, tetapi diarahkan ke halaman sign in saat menyimpan favorit atau catatan.
- Profil: ubah nama, foto profil, jumlah favorit, dan sign out.

### FR-8 Pengembangan Tambahan (P2)

- Pengurutan daftar (A–Z, wilayah).
- Mode gelap.
- Tombol "Buka di Peta" (intent ke Google Maps) memakai koordinat desa.
- Berbagi informasi desa ke aplikasi lain.
- Badge "Baru dilihat" atau riwayat penelusuran.

## 8. Kebutuhan Non-Fungsional

| Kategori | Kebutuhan |
| --- | --- |
| Performa | Daftar dan pencarian responsif (di bawah 300 ms untuk 50 data). Gunakan `ListView/GridView.builder` dan cache gambar. |
| Offline | Seluruh data teks dan foto utama tersedia offline (aset lokal). Galeri jaringan memakai cache dan placeholder saat gagal. |
| Keamanan | Hash kata sandi, key enkripsi di secure storage, tidak ada data sensitif di log. |
| Usabilitas | Antarmuka Bahasa Indonesia, kontras warna memadai, target sentuh minimal 48 dp. |
| Kompatibilitas | Android (utama) dan Web/Desktop (didukung proyek Flutter). |
| Pemeliharaan | Struktur folder terpisah (models, data, providers, screens, widgets) dan lulus `flutter analyze`. |

## 9. Model Data

Model `Candi` diganti menjadi `DesaWisata`.

```dart
class DesaWisata {
  final String id;              // unik, mis. 'penglipuran'
  final String name;            // nama desa
  final String province;        // untuk filter wilayah
  final String regency;         // kabupaten/kota
  final String location;        // alamat lengkap tampilan
  final String description;
  final List<String> attractionTypes; // alam, budaya, kuliner, edukasi, petualangan
  final List<String> attractions;     // daftar atraksi
  final List<String> cultures;        // budaya/tradisi
  final List<String> activities;      // aktivitas
  final List<String> facilities;      // fasilitas
  final String bestTime;        // waktu terbaik berkunjung
  final String howToReach;      // info akses
  final String imageAsset;      // foto utama (aset lokal)
  final List<String> imageUrls; // galeri
  final double? latitude, longitude; // opsional (P2)
}

class UserNote {
  final String villageId;
  final String text;
  final DateTime updatedAt;
}
```

### Kunci Penyimpanan Lokal

| Kunci | Isi |
| --- | --- |
| `isSignedIn`, `fullname`, `username`, `password`, `key`, `iv` | Autentikasi (sudah ada) |
| `favorites_<username>` | Daftar `id` desa favorit |
| `notes_<username>` | Peta `villageId` ke catatan (JSON) |
| `profile_image_path` | Path foto profil |

### Contoh Data Awal (Usulan)

Kelompok dapat memvalidasi dan melengkapi data berikut dari sumber resmi (misalnya Kemenparekraf/Jadesta) sebelum dimasukkan.

| Desa | Provinsi | Jenis Atraksi Utama |
| --- | --- | --- |
| Penglipuran | Bali | Budaya, edukasi |
| Nglanggeran | DI Yogyakarta | Alam, petualangan |
| Pujon Kidul | Jawa Timur | Alam, edukasi |
| Tete Batu | Nusa Tenggara Barat | Budaya, alam |
| Wae Rebo | Nusa Tenggara Timur | Budaya, petualangan |
| Sade | Nusa Tenggara Barat | Budaya |
| Ponggok | Jawa Tengah | Alam |
| Kete Kesu | Sulawesi Selatan | Budaya |
| Pulesari | DI Yogyakarta | Edukasi, kuliner |
| Tanjung Bunga | Kepulauan Riau | Alam, bahari |

## 10. Alur Pengguna dan Navigasi

**Navigasi utama (bottom navigation, 4 tab):** Beranda · Cari · Favorit · Profil.

**Alur utama:**

1. Buka aplikasi, lihat daftar desa di Beranda.
2. Ketuk **Cari**, ketik kata kunci dan/atau pilih filter wilayah dan jenis atraksi.
3. Ketuk kartu desa, buka **Detail** (atraksi, budaya, aktivitas, fasilitas).
4. Ketuk ikon favorit. Jika belum sign in, diarahkan ke **Sign In** atau **Sign Up**, lalu kembali.
5. Tulis **catatan** pada desa terpilih.
6. Buka tab **Favorit** untuk melihat desa tersimpan dan catatannya.

**Rute:** `/` (MainScreen), `/signin`, `/signup`, serta `DetailScreen` lewat `Navigator.push`.

## 11. Rencana Perubahan dari Kode Referensi

| Berkas | Perubahan |
| --- | --- |
| `models/candi.dart` | Ganti menjadi `desa_wisata.dart` dengan field di bagian 9; hapus `isFavorite` |
| `data/candi_data.dart` | Ganti menjadi `desa_data.dart` berisi minimal 10 desa |
| `providers/favorite_provider.dart` | Gunakan `id`, kunci per pengguna, simpan saat `clearAll` jika diperlukan |
| `providers/` (baru) | Tambah `notes_provider.dart` |
| `providers/` (baru) | Tambah `filter_provider.dart` atau state filter di `SearchScreen` |
| `screens/search_screen.dart` | Tambah chip filter, pencarian multi-atribut, debounce |
| `screens/detail_screen.dart` | Tambah bagian atraksi, budaya, aktivitas, fasilitas, catatan |
| `screens/home_screen.dart`, `widgets/item_card.dart` | Sesuaikan teks dan tampilan (wilayah, jenis atraksi); bersihkan `TODO` |
| `screens/favorite_screen.dart` | Tambah `AppBar`, indikator catatan |
| `utils/crypto_helper.dart` | Hash kata sandi, key ke secure storage |
| `main.dart`, `pubspec.yaml` | Ubah judul, nama paket, tema, dan deskripsi; ganti ikon dan logo |
| `images/` | Ganti aset candi dengan foto desa wisata |
| `README.md` | Tulis dokumentasi proyek |

## 12. Rencana Pengembangan dan Pembagian Tugas

| Fase | Cakupan | Penanggung Jawab (Usulan) |
| --- | --- | --- |
| 1. Data dan model | Riset konten, `DesaWisata`, `desa_data.dart`, aset foto | M Hafizh Muhyiddin |
| 2. Beranda dan kartu | Grid, `ItemCard`, tema dan branding | M Raihan Al Lutfi |
| 3. Pencarian dan filter | Search multi-atribut, chip filter provinsi dan jenis atraksi | M Mario Al Zaky |
| 4. Detail, favorit, catatan | Detail lengkap, `FavoriteProvider`, `NotesProvider` | M Ikbal Pratama |
| 5. Autentikasi, profil, QA | Perbaikan keamanan, pengujian, dokumentasi, laporan | FX Paber Bambang Silalahi |

Pembagian di atas adalah usulan dan dapat disesuaikan oleh kelompok.

## 13. Skenario Pengujian (Acceptance Criteria)

| ID | Skenario | Hasil yang Diharapkan |
| --- | --- | --- |
| T-01 | Buka aplikasi | Minimal 10 desa tampil di grid |
| T-02 | Cari "bali" | Hanya desa di Bali (atau yang cocok) tampil |
| T-03 | Pilih filter provinsi dan jenis atraksi | Daftar sesuai kombinasi filter, ada tombol reset |
| T-04 | Cari kata tanpa hasil | Muncul pesan "Desa tidak ditemukan" |
| T-05 | Buka detail | Atraksi, budaya, aktivitas, fasilitas, dan galeri tampil |
| T-06 | Favorit tanpa sign in | Diarahkan ke halaman sign in |
| T-07 | Tambah favorit lalu tutup dan buka ulang aplikasi | Favorit masih tersimpan |
| T-08 | Tambah, ubah, hapus catatan | Perubahan tersimpan dan tampil setelah restart |
| T-09 | Sign up dengan kata sandi kurang dari 8 karakter | Ditolak dengan pesan kesalahan |
| T-10 | Sign out lalu sign in dengan akun lain | Favorit dan catatan terpisah per akun |
| T-11 | Jalankan tanpa internet | Teks dan foto utama tetap tampil; galeri menampilkan placeholder |

## 14. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
| --- | --- | --- |
| Data desa tidak akurat | Informasi menyesatkan | Gunakan sumber resmi (Kemenparekraf/Jadesta, situs desa) dan cantumkan sumber |
| Hak cipta foto | Pelanggaran lisensi | Gunakan foto milik sendiri, lisensi terbuka, atau sumber yang diizinkan, dan cantumkan kredit |
| URL galeri tidak aktif | Galeri kosong | Aset lokal cadangan dan `errorWidget` |
| Keamanan kata sandi lemah | Data akun mudah diekstrak | Hash kata sandi dan secure storage |
| Beban kerja tidak merata | Keterlambatan | Pembagian per fitur dan review kode lewat Git |

## 15. Pertanyaan Terbuka

1. Berapa jumlah desa minimum yang diminta dosen?
2. Apakah autentikasi wajib dipertahankan, atau cukup favorit lokal tanpa login?
3. Apakah koordinat dan integrasi peta (P2) diperlukan untuk penilaian?
4. Daftar jenis atraksi dan provinsi akhir yang dipakai pada filter.

---

*Dokumen ini disusun berdasarkan deskripsi tugas kelompok dan analisis kode proyek `wisata_candi`.*
