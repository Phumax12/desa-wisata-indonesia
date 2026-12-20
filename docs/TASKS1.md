# TASKS.md — Aplikasi Desa Wisata Indonesia

Daftar tugas implementasi untuk agen (Google Antigravity). Dasar: PRD "Desa Wisata Indonesia (Kelompok 3)".
Basis kode: proyek Flutter `wisata_candi` yang sudah ada di repositori ini. Domain diubah dari *Candi* menjadi *Desa Wisata*.

## Aturan Umum (baca dulu)

- **Tanpa database dan tanpa backend.** Semua data desa adalah data statis di dalam aplikasi (file Dart). Data pengguna (akun, favorit, catatan) disimpan lokal dengan `shared_preferences`. Jangan menambah Firebase, SQLite, Hive, atau API eksternal.
- Bahasa antarmuka: **Bahasa Indonesia**.
- Pertahankan arsitektur: `provider` + `ChangeNotifier`, struktur folder `models/ data/ providers/ screens/ widgets/ utils/`.
- Pertahankan tema Material 3 deep purple kecuali tugas menyebut lain.
- Setiap fase selesai: jalankan `flutter pub get`, `flutter analyze` (harus bersih), dan `flutter run` (tanpa crash). Centang tugas hanya jika sudah diverifikasi.
- Jangan menghapus fitur yang sudah jalan (sign in/up, profil, galeri, Hero animation).
- Path impor memakai `package:wisata_candi/...` (nama paket tetap `wisata_candi`, kecuali Tugas 9.2 diputuskan lain).
- Prioritas: **P0** wajib, **P1** penting, **P2** tambahan.

---

## Fase 0 — Akun Contoh (kerjakan PERTAMA)

Tujuan: aplikasi bisa langsung dicoba login tanpa harus sign up. Aplikasi ini tidak punya peran admin; jenis pengguna mengikuti persona pada PRD, jadi dibuat **satu akun contoh per persona**.

### Akun contoh yang harus tersedia

| Jenis pengguna (persona) | Nama lengkap | Username | Kata sandi |
|---|---|---|---|
| Wisatawan domestik | Budi Wisatawan | `wisatawan` | `Wisata123` |
| Pecinta budaya | Sari Budaya | `budaya` | `Budaya123` |
| Perencana perjalanan | Rama Planner | `planner` | `Planner123` |

Semua kata sandi minimal 8 karakter (sesuai validasi sign up).

### Tugas

- [ ] **0.1 (P0) Dukung banyak akun di penyimpanan lokal.** Saat ini `CryptoHelper` hanya menyimpan satu akun (kunci `fullname`, `username`, `password`, `key`, `iv`; sign up kedua menimpa yang lama). Ubah supaya menyimpan **daftar akun** (misalnya satu string JSON di kunci `users`, berisi `username`, `fullname`, `passwordHash`, `salt`).
  - Tambah method: `registerUser`, `findUser(username)`, `verifyLogin(username, password)`, `updateName(username, newName)`.
  - Sign up menolak username yang sudah dipakai (pesan: "Nama pengguna sudah terdaftar").
- [ ] **0.2 (P0) Simpan kata sandi sebagai hash, bukan teks yang bisa didekripsi.** Tambah paket `crypto` di `pubspec.yaml`; pakai SHA-256 dengan salt acak per akun. Hapus penyimpanan `key` dan `iv` AES untuk kata sandi. Boleh mempertahankan `encrypt` hanya jika masih dipakai untuk field lain.
- [ ] **0.3 (P0) Buat `lib/data/seed_users.dart`** berisi tiga akun contoh pada tabel di atas.
- [ ] **0.4 (P0) Seed otomatis saat pertama kali aplikasi dijalankan.** Di `main()`, sebelum `runApp`, panggil `CryptoHelper.seedDemoUsers()` yang:
  - hanya menambahkan akun contoh yang belum ada (idempotent, jangan menimpa akun milik pengguna),
  - memakai penanda `demo_seeded_v1` di `shared_preferences` agar tidak diulang.
- [ ] **0.5 (P0) Sesuaikan `AuthProvider` dan layar auth.** `SignInScreen` memakai `verifyLogin`; `SignUpScreen` memakai `registerUser`; `ProfileScreen` mengubah nama lewat `updateName(username, ...)`. Setelah sign in, `AuthProvider` menyimpan `currentUsername` (untuk Fase 4 dan 5).
- [ ] **0.6 (P1) Tampilkan info akun contoh di `SignInScreen`**: kartu kecil "Akun contoh" berisi tiga username dan kata sandi, dengan tombol "Isi otomatis" yang mengisi kolom username dan kata sandi. Bungkus dengan `kDebugMode` atau tandai jelas sebagai fitur demo yang mudah dihapus.
- [ ] **0.7 (P0) Verifikasi.** Instal bersih (hapus data aplikasi) lalu buka aplikasi. Sign in berhasil dengan ketiga akun. Sign up akun baru tetap bisa dan tidak menghapus akun contoh. Sign in dengan kata sandi salah menampilkan pesan kesalahan.

**Selesai Fase 0 jika:** ketiga akun contoh bisa login pada instalasi baru, dan `flutter analyze` bersih.

---

## Fase 1 — Model dan Data Desa Wisata

- [ ] **1.1 (P0) Buat `lib/models/desa_wisata.dart`** (ganti `candi.dart`) dengan field: `id`, `name`, `province`, `regency`, `location`, `description`, `attractionTypes` (List<String>), `attractions`, `cultures`, `activities`, `facilities`, `bestTime`, `howToReach`, `imageAsset`, `imageUrls`, dan opsional `latitude`, `longitude`. **Tidak ada** field `isFavorite`.
- [ ] **1.2 (P0) Buat `lib/data/desa_data.dart`** (ganti `candi_data.dart`) berisi **minimal 10 desa dari minimal 4 provinsi**. Usulan: Penglipuran (Bali), Nglanggeran (DI Yogyakarta), Pujon Kidul (Jawa Timur), Tete Batu (NTB), Wae Rebo (NTT), Sade (NTB), Ponggok (Jawa Tengah), Kete Kesu (Sulawesi Selatan), Pulesari (DI Yogyakarta), Tanjung Bunga (Kepulauan Riau).
  - Semua field wajib terisi, `id` unik berformat slug (contoh: `penglipuran`).
  - `attractionTypes` hanya memakai nilai dari enum/konstanta: `Alam`, `Budaya`, `Kuliner`, `Edukasi`, `Petualangan`.
  - Tulis deskripsi dengan kata-kata sendiri; beri komentar `// TODO: verifikasi dengan sumber resmi (Kemenparekraf/Jadesta)` pada data yang belum dicek.
- [ ] **1.3 (P0) Siapkan aset foto.** Taruh foto utama tiap desa di `images/` (satu file per desa). Jika foto asli belum ada, pakai `images/placeholder_image.png` sementara dan beri catatan di bagian bawah `TASKS.md` (bagian Catatan). Hapus aset candi yang tidak dipakai setelah migrasi selesai.
- [ ] **1.4 (P1) Buat `lib/data/filter_options.dart`** berisi daftar provinsi (diturunkan dari data) dan daftar jenis atraksi.
- [ ] **1.5 (P0) Ganti semua impor dan penggunaan `Candi`/`candiList`** menjadi `DesaWisata`/`desaList` di seluruh `lib/`. Hapus berkas lama setelah tidak ada referensi.

**Selesai Fase 1 jika:** aplikasi dapat dikompilasi dan beranda menampilkan data desa (tampilan boleh belum final).

---

## Fase 2 — Beranda dan Kartu (FR-1)

- [ ] **2.1 (P0)** `HomeScreen`: judul "Desa Wisata Indonesia", grid 2 kolom memakai `desaList`.
- [ ] **2.2 (P0)** `ItemCard`: tampilkan foto, nama desa, dan teks "Kabupaten, Provinsi" atau jenis atraksi utama. Pertahankan Hero animation (`tag` pakai `id`, bukan path gambar, supaya unik antar layar). Hapus semua komentar `TODO` bawaan modul praktikum.
- [ ] **2.3 (P1)** Tambah ikon favorit kecil pada kartu (toggle cepat; aturan login sama seperti Fase 4).
- [ ] **2.4 (P1)** Tampilkan status kosong jika daftar kosong.
- [ ] **2.5 (P0)** Ubah judul app di `main.dart` (`title`), logo, dan ikon (ganti `images/logo_candi.png` dengan logo baru atau placeholder).

---

## Fase 3 — Pencarian dan Filter (FR-3, FR-4)

- [ ] **3.1 (P0) Buat `lib/providers/search_filter_provider.dart`** (atau state terpusat di `SearchScreen`) berisi: kata kunci, provinsi terpilih, jenis atraksi terpilih, dan getter `filteredDesa`.
- [ ] **3.2 (P0) Pencarian multi-atribut** (tidak peka huruf besar/kecil): nama, province, regency, location, `attractions`, `cultures`. Tambahkan debounce sekitar 250 ms.
- [ ] **3.3 (P0) Filter provinsi** (dropdown atau chip) dan **filter jenis atraksi** (chip multi-pilih). Filter dikombinasikan dengan pencarian teks (logika AND).
- [ ] **3.4 (P0)** Tampilkan chip filter aktif, tombol "Reset filter", dan teks jumlah hasil ("12 desa ditemukan").
- [ ] **3.5 (P0)** Status kosong: "Desa tidak ditemukan" dengan saran mengubah kata kunci atau reset filter.
- [ ] **3.6 (P1)** Tombol hapus teks pada kolom pencarian tetap berfungsi (sudah ada, pastikan tidak rusak).
- [ ] **3.7 (P2)** Pengurutan hasil: A–Z dan berdasarkan provinsi.

---

## Fase 4 — Halaman Detail, Favorit (FR-2, FR-5)

- [ ] **4.1 (P0) `DetailScreen` lengkap**, urutan bagian:
  1. Foto utama (Hero) + tombol kembali
  2. Nama, lokasi (desa, kabupaten, provinsi), tombol favorit
  3. Deskripsi singkat, waktu terbaik berkunjung, cara menuju lokasi
  4. **Atraksi wisata** (daftar)
  5. **Budaya dan tradisi**
  6. **Aktivitas**
  7. **Fasilitas** (chip atau grid dengan ikon)
  8. Galeri (pertahankan zoom dengan `InteractiveViewer`)
  9. Catatan pengguna (Fase 5)
- [ ] **4.2 (P0)** Buat widget bersama `lib/widgets/info_section.dart` (judul bagian + daftar item) agar bagian 4–7 tidak menduplikasi kode.
- [ ] **4.3 (P0) Refaktor `FavoriteProvider`:** simpan `id` desa (bukan nama); kunci penyimpanan **per akun**: `favorites_<username>`. `load()` dipanggil setelah sign in dengan username aktif; `clearAll()` hanya membersihkan state memori saat sign out (data tersimpan tidak dihapus).
- [ ] **4.4 (P0)** Pengguna belum sign in yang menekan favorit diarahkan ke `/signin` dengan SnackBar (perilaku sudah ada). Setelah sign in berhasil, kembali ke halaman sebelumnya jika memungkinkan.
- [ ] **4.5 (P0)** `FavoriteScreen`: tambah `AppBar` berjudul "Favorit", grid desa favorit, status kosong "Belum ada desa favorit". Jika belum sign in, tampilkan ajakan sign in.
- [ ] **4.6 (P0) Verifikasi persistensi:** tambah favorit, tutup aplikasi sepenuhnya, buka lagi, favorit masih ada. Favorit akun `wisatawan` tidak muncul di akun `budaya`.
- [ ] **4.7 (P1)** Galeri: tangani gagal muat (offline) dengan `errorWidget` yang rapi dan placeholder; jangan menampilkan ikon error mentah.

---

## Fase 5 — Catatan Pengguna (FR-6)

- [ ] **5.1 (P1) Buat model `lib/models/user_note.dart`** (`villageId`, `text`, `updatedAt`) dengan `toJson`/`fromJson`.
- [ ] **5.2 (P1) Buat `lib/providers/notes_provider.dart`:** simpan map `villageId -> UserNote` sebagai JSON di kunci `notes_<username>`; method `load`, `getNote`, `saveNote`, `deleteNote`; `notifyListeners` setelah perubahan.
- [ ] **5.3 (P1) UI catatan di `DetailScreen`:** tombol "Tambah catatan", dialog atau bottom sheet dengan `TextField` multi-baris, tombol Simpan, Ubah, Hapus (dengan konfirmasi hapus), dan tampilkan waktu terakhir diubah. Wajib sign in (arahkan ke `/signin` jika belum).
- [ ] **5.4 (P1)** `FavoriteScreen`: tampilkan ikon/indikator pada desa yang sudah punya catatan.
- [ ] **5.5 (P1)** Daftarkan `NotesProvider` di `MultiProvider` pada `main.dart`; muat setelah sign in dan kosongkan state saat sign out.
- [ ] **5.6 (P1) Verifikasi:** tambah, ubah, hapus catatan; tutup dan buka ulang aplikasi, catatan tetap ada; catatan terpisah per akun.

---

## Fase 6 — Profil dan Navigasi

- [ ] **6.1 (P0)** `ProfileScreen`: tampilkan username, nama, jumlah favorit, jumlah catatan; ubah nama dan foto profil tetap berfungsi dengan penyimpanan multi-akun. Foto profil disimpan per akun (`profile_image_<username>`).
- [ ] **6.2 (P0)** Sign out membersihkan state di `AuthProvider`, `FavoriteProvider`, `NotesProvider`; data tersimpan tidak dihapus.
- [ ] **6.3 (P1)** `MainScreen`: ganti `_children[_currentIndex]` dengan `IndexedStack` agar state tab (scroll, kata kunci pencarian) tidak hilang. Label tab: Beranda, Cari, Favorit, Profil.
- [ ] **6.4 (P1)** Beri `AppBar` yang konsisten pada semua tab.

---

## Fase 7 — Fitur Tambahan (opsional, P2)

- [ ] **7.1** Mode gelap (toggle di Profil, simpan preferensi di `shared_preferences`).
- [ ] **7.2** Tombol "Buka di Peta" memakai `url_launcher` dengan koordinat desa (isi `latitude`/`longitude` pada data).
- [ ] **7.3** Tombol bagikan informasi desa memakai `share_plus`.
- [ ] **7.4** Riwayat "Baru dilihat" (simpan 10 `id` terakhir secara lokal).

---

## Fase 8 — Kualitas dan Pengujian

- [ ] **8.1 (P0)** `flutter analyze` tanpa error dan warning.
- [ ] **8.2 (P0)** Perbarui `test/widget_test.dart` (tes bawaan kemungkinan gagal setelah perubahan). Tambah tes unit untuk: pencarian dan filter (`filteredDesa`), `FavoriteProvider` (toggle, persist per akun, dengan `SharedPreferences.setMockInitialValues`), `NotesProvider` (CRUD), dan `CryptoHelper` (hash, `verifyLogin`, seed idempotent).
- [ ] **8.3 (P0) Uji manual sesuai skenario PRD:**

| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| T-01 | Buka aplikasi | Minimal 10 desa tampil di grid |
| T-02 | Cari "bali" | Hanya desa yang cocok tampil |
| T-03 | Pilih filter provinsi + jenis atraksi | Daftar sesuai kombinasi, ada tombol reset |
| T-04 | Cari kata tanpa hasil | Muncul "Desa tidak ditemukan" |
| T-05 | Buka detail | Atraksi, budaya, aktivitas, fasilitas, galeri tampil |
| T-06 | Favorit tanpa sign in | Diarahkan ke sign in |
| T-07 | Tambah favorit, tutup dan buka ulang | Favorit masih tersimpan |
| T-08 | Tambah, ubah, hapus catatan | Tersimpan dan tampil setelah restart |
| T-09 | Sign up dengan kata sandi < 8 karakter | Ditolak dengan pesan kesalahan |
| T-10 | Sign out lalu sign in akun lain | Favorit dan catatan terpisah per akun |
| T-11 | Jalankan tanpa internet | Teks dan foto utama tampil; galeri menampilkan placeholder |
| T-12 | Instalasi bersih, sign in tiga akun contoh | Semua berhasil login |

- [ ] **8.4 (P1)** Uji di minimal dua target (Android emulator dan Chrome/Web atau desktop).

---

## Fase 9 — Dokumentasi dan Pembersihan

- [ ] **9.1 (P0)** Ganti `README.md` dengan: deskripsi aplikasi, daftar fitur, cara menjalankan (`flutter pub get`, `flutter run`), **tabel akun contoh**, struktur folder, dan anggota kelompok (5 nama dan NIM sesuai PRD).
- [ ] **9.2 (P1)** Perbarui `description` di `pubspec.yaml`. Mengganti nama paket (`wisata_candi`) bersifat opsional dan berisiko; jika dilakukan, perbarui semua impor, `AndroidManifest.xml`, dan folder Kotlin.
- [ ] **9.3 (P1)** Hapus kode dan aset yang tidak terpakai (aset candi, berkas lama, komentar `TODO` modul praktikum).
- [ ] **9.4 (P1)** Tambahkan bagian kredit sumber data dan foto di `README.md`.

---

## Definition of Done (keseluruhan)

1. Tiga akun contoh langsung bisa dipakai login pada instalasi baru.
2. Fitur P0 pada Fase 1–4 dan 6 berfungsi; fitur P1 pada Fase 5 berfungsi.
3. Tidak ada database atau backend; semua data tersimpan lokal.
4. `flutter analyze` bersih, tes lulus, tidak ada crash pada alur utama.
5. `README.md` lengkap dengan tabel akun contoh.

## Catatan

- Perubahan teknis dari kode referensi yang sudah tercakup di atas: hapus `isFavorite`, favorit berbasis `id` dan per akun, hash kata sandi, dukungan multi-akun, `IndexedStack`, pembersihan `TODO` dan README.
- Kata sandi akun contoh sengaja sederhana dan hanya untuk demo. Hapus atau nonaktifkan kartu "Akun contoh" (Tugas 0.6) dan seed (Tugas 0.4) jika aplikasi akan dirilis.
- Daftar aset foto yang masih memakai placeholder: tidak ada. Delapan desa memakai foto spesifik berlisensi terbuka; Pulesari dan Tanjung Bunga memakai foto representatif wilayah dan diberi label di aplikasi.
