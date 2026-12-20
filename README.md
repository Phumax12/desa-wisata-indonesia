# Desa Wisata Indonesia

Aplikasi Flutter untuk menjelajahi desa wisata di Indonesia. Pengguna dapat mencari dan memfilter destinasi, membaca informasi wisata, menyimpan favorit, serta menulis catatan pribadi secara lokal.

## Fitur

- Katalog 10 desa wisata dari 8 provinsi dengan informasi atraksi, budaya, aktivitas, fasilitas, waktu kunjungan, dan akses.
- Pencarian multi-atribut, filter provinsi dan jenis atraksi, serta pengurutan nama/provinsi.
- Detail desa dengan galeri yang dapat diperbesar, tautan peta, dan fitur berbagi.
- Autentikasi lokal multi-akun dengan hash SHA-256 dan salt acak.
- Favorit, catatan, foto profil, dan preferensi tema tersimpan di perangkat per akun.
- Tab dengan state terjaga, profil, tema gelap, dan riwayat 10 desa terakhir.
- Foto destinasi tersedia sebagai aset lokal sehingga katalog tetap tampil offline.

## Menjalankan aplikasi

Pastikan Flutter SDK tersedia, lalu jalankan:

```shell
flutter pub get
flutter run
```

Jalankan pemeriksaan dan tes:

```shell
flutter analyze
flutter test
```

## Akun contoh

Akun contoh ditambahkan otomatis pada pemakaian pertama. Akun tersebut hanya untuk demo dan ditampilkan pada layar masuk dalam mode debug.

| Persona | Nama | Username | Kata sandi |
|---|---|---|---|
| Wisatawan domestik | Budi Wisatawan | `wisatawan` | `Wisata123` |
| Pecinta budaya | Sari Budaya | `budaya` | `Budaya123` |
| Perencana perjalanan | Rama Planner | `planner` | `Planner123` |

## Struktur utama

```text
lib/
├── data/       # Data desa, pilihan filter, dan akun contoh
├── models/     # Model DesaWisata dan UserNote
├── providers/  # State akun, pencarian, favorit, catatan, tema, dan riwayat
├── screens/    # Beranda, pencarian, detail, favorit, profil, autentikasi
├── utils/      # Hash kata sandi dan penyimpanan akun
└── widgets/    # Kartu desa, bagian informasi, dan gambar
images/
├── logo_desa_wisata.png
├── placeholder_image.png
└── villages/   # Foto destinasi yang dikompresi dan kredit sumbernya di bawah
```

## Anggota kelompok

| Nama | NIM |
|---|---|
| M Hafizh Muhyiddin | 2428240127 |
| M Raihan Al Lutfi | 2428240156 |
| M Mario Al Zaky | 2428240157 |
| M Ikbal Pratama | 2428240135 |
| FX Paber Bambang Silalahi | 2428240123 |

## Sumber data dan kredit foto

Foto berikut diunduh dari Wikimedia Commons atau Flickr melalui Openverse, lalu dikompresi/dikonversi ke JPEG untuk penggunaan offline. Kredit dan lisensi sumber dipertahankan. Foto berlisensi BY-SA tetap mengikuti ketentuan ShareAlike lisensinya.

| Aset | Sumber foto dan kreator | Lisensi |
|---|---|---|
| `penglipuran.jpg` | [Penglipuran Village Bali 1 — Kiara Juliane](https://commons.wikimedia.org/w/index.php?curid=74677343) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `nglanggeran.jpg` | [Bukit Nglanggeran — JV06Nofi Andari](https://commons.wikimedia.org/w/index.php?curid=22889156) | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| `pujon_kidul.jpg` | [Pemandangan Sawah di Cafe Sawah, Pujon Kidul — Alyaamani2002](https://commons.wikimedia.org/w/index.php?curid=171049558) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `tete_batu.jpg` | [near-tetebatu — rezendi](https://www.flickr.com/photos/12601730@N00/99516017) | [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| `wae_rebo.jpg` | [Wae Rebo village, Flores — Sari Soemargo-Kessler](https://commons.wikimedia.org/w/index.php?curid=76805713) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `sade.jpg` | [Desa Sade, Lombok — aainayyahm](https://commons.wikimedia.org/w/index.php?curid=87201825) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `ponggok.jpg` | [Umbul Ponggok — Tommy Gustaviano Yeza](https://commons.wikimedia.org/w/index.php?curid=35903125) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `kete_kesu.jpg` | [Kete' Kesu' Toraja — Ansensius](https://commons.wikimedia.org/w/index.php?curid=73123131) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `pulesari_sleman.jpg` | [Landscape of Sleman Regency — Firzafp](https://commons.wikimedia.org/w/index.php?curid=132336425) | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| `tanjung_bunga_bintan.jpg` | [Bintan Beach, Indonesia — jaysonh](https://commons.wikimedia.org/w/index.php?curid=57779261) | [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) |

Foto untuk Pulesari menunjukkan wilayah Kabupaten Sleman (diambil dari Tebing Breksi), bukan lokasi spesifik Desa Pulesari. Foto untuk Tanjung Bunga menunjukkan pantai di Pulau Bintan, bukan lokasi spesifik desa; keduanya diberi label ilustrasi di aplikasi karena belum ditemukan foto spesifik berlisensi terbuka. Deskripsi desa juga merupakan ringkasan awal dan perlu diverifikasi dengan sumber resmi seperti Kemenparekraf/Jadesta atau pengelola setempat.
