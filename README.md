
# InvenRent — Sistem Inventaris & Penyewaan Barang Organisasi

Aplikasi mobile Sistem Inventaris dan Penyewaan Barang Organisasi berbasis **Flutter** dan **SQLite**. Menggantikan pencatatan inventaris manual di tabel dokumen yang tidak terlacak peminjamannya.

Nama InvenRent itu sebenarnya gabungan dari dua kata bahasa Inggris:
Inven → dari Inventory (inventaris / daftar barang)
Rent → dari Rent (sewa / menyewakan)
Jadi InvenRent = Inventaris + Rental/Sewa. Nama ini dipilih karena langsung menggambarkan dua fungsi utama aplikasi:
Manajemen Inventaris — mengelola data aset organisasi (nama, kondisi, total, stok tersedia).
Penyewaan Barang — mencatat siapa yang menyewa, berapa unit, kapan pinjam, kapan kembali, dan stok otomatis berkurang/bertambah.

## Masalah yang Diselesaikan

Data inventaris organisasi masih dicatat manual di tabel dokumen per bulan (kolom kondisi Baik, Cukup Baik, Tidak Baik). Saat ada yang meminjam atau menyewa barang, tidak ada catatan siapa yang membawa dan kapan kembali, sehingga stok sulit dipantau. Aplikasi ini memusatkan data aset, transaksi penyewaan, pengembalian, dan ringkasan kondisi dalam satu sistem lokal di HP: pengurus dapat menambah/mengubah/menghapus aset, mencatat penyewaan lengkap dengan asal organisasi dan kontak, mengembalikan barang dengan stok otomatis bertambah, serta melihat ringkasan kondisi aset.

## Identitas

- **Nama:** Claudya Ayu Lestari
- **NIM:** 701240047  
- **Kelas:** 5B Sistem Informasi  
- **Mata Kuliah:** Pemrograman Mobile  
- **Dosen Pengampu:**  Ahmad Nasukha, S.Hum., M.S.I
- **Program Studi:** Sistem Informasi, UIN Sulthan Thaha Saifuddin Jambi

## Fitur

### Umum
- Splash screen dengan logo dan animasi loading
- Tema Material 3, dark mode otomatis mengikuti sistem
- Loading, empty state, dan error state di setiap layar data
- Pencarian, filter, dan sortir aset
- Pencarian dan filter transaksi sewa

### Kelola Aset
- CRUD aset: tambah, lihat, ubah, hapus (dengan dialog konfirmasi)
- Filter kondisi: Baik / Cukup Baik / Tidak Baik
- Sortir: Nama A–Z, Nama Z–A, stok tersedia terbanyak
- Detail aset dengan riwayat sewa per aset

### Penyewaan
- Catat penyewaan: nama penyewa, asal organisasi/divisi, kontak/WA, jumlah unit, tanggal sewa, rencana kembali, keperluan
- Pengembalian barang dengan dialog konfirmasi
- Stok tersedia otomatis berkurang saat sewa aktif dan bertambah saat dikembalikan (dihitung dari total dikurangi jumlah sewa berstatus Dipinjam)
- Badge jumlah sewa aktif di tab Transaksi

### Beranda
- Kartu statistik: total aset, tersedia, dipinjam, jenis aset
- Grafik kondisi aset
- Akses cepat: Tambah Barang, Scan QR (placeholder), Pinjam & Sewa, Laporan (ringkasan)
- Aktivitas terbaru (3 transaksi terakhir)

## Screenshot

|Splash Screen| Beranda | Daftar Aset |
|---|---|---|
| ![Splash Screen](screenshot/splash_screen.jpeg) | ![Beranda](screenshot/beranda.jpeg) | ![Daftar Aset](screenshot/daftar_aset.jpeg) | !

| Detail Aset| From Aset | From Sewa |
|---|---|---|
| ![Detail Aset](screenshot/detail_aset.jpeg) | ![From aset](screenshot/from_aset.jpeg) | ![From Sewa](screenshot/from_sewa.jpeg) | !

| Daftar Sewa | Dialog Hapus Aset | Dialog Pegembalian Barang|
|---|---|---|
| ![Daftar Sewa](screenshot/from_sewa.jpeg) | ![Dialog Hapus Aset](screenshot/daftar_sewa.jpeg) | ![Dialog Pegembalian Barang](screenshot/pengembalian.jpeg) |

| Profil | 
|---|
| ![Profil ](screenshot/profil.jpeg) |

## Teknologi dan Paket

| Komponen | Versi / Keterangan |
|---|---|
| Flutter | 3.x (Dart 3.x, Material 3) |
| provider | ^6.1.2 (state management) |
| sqflite | ^2.3.3 (database SQLite lokal) |
| path | ^1.9.0 (penyusun path database) |
| intl | ^0.19.0 (format tanggal) |
| flutter_launcher_icons | ^0.14.3 (dev, pembuat ikon aplikasi) |
| Backend | SQLite lokal (tanpa internet) |

## Struktur Proyek

```
lib/
├── main.dart
├── models/      # Aset, Sewa
├── services/    # DatabaseService (SQLite)
├── providers/   # AsetProvider, SewaProvider
├── screens/     # Splash, Home, Dashboard, Daftar/Detail/Form Aset, Daftar/Form Sewa
└── widgets/     # common.dart (LoadingView, EmptyView, ErrorView, helper)
test/
└── aset_test.dart
```

## Skema Database

**Tabel `aset`**

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | kunci utama |
| nama | TEXT | nama aset |
| kondisi | TEXT | Baik / Cukup Baik / Tidak Baik |
| total | INTEGER | jumlah unit |
| keterangan | TEXT | catatan (misal "Rusak") |

**Tabel `sewa`**

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | kunci utama |
| aset_id | INTEGER FK → aset.id | aset yang disewa (ON DELETE CASCADE) |
| penyewa | TEXT | nama penyewa |
| asal | TEXT | asal organisasi/divisi |
| kontak | TEXT | nomor WA/HP |
| jumlah | INTEGER | unit yang disewa |
| tgl_sewa | TEXT | format yyyy-MM-dd |
| tgl_rencana_kembali | TEXT | rencana kembali (opsional) |
| tgl_kembali | TEXT | kosong selama belum kembali |
| keperluan | TEXT | acara/tujuan (opsional) |
| status | TEXT | Dipinjam / Dikembalikan |

Stok tersedia tidak disimpan, melainkan dihitung: `total - SUM(jumlah sewa berstatus Dipinjam)`. Ini mencegah data stok tidak sinkron.

## Cara Menjalankan

```bash
git clone https://github.com/Claudya-ayu/uas-mobile-701240047-invenrent.git
cd uas-mobile-701240047-invenrent
flutter pub get
flutter run
```

Aplikasi menggunakan SQLite lokal (`sqflite`), jadi **jalankan di Android (HP/emulator)**, bukan Flutter Web (Chrome).

Menjalankan test dan analisis kode:

```bash
flutter analyze
flutter test
```

Membuat APK release:

```bash
flutter build apk --release
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`.

## Unduh APK dan Video

- APK Release: [InvenRent_701240047_v1.0.0.apk](https://github.com/Claudya-ayu/uas-mobile-701240047-invenrent/releases/download/v1.0.0/InvenRent_701240047_v1.0.0.apk)
- Video penjelasan: [link video] : https://drive.google.com/file/d/1gXrFSmEROgUTRC2YfBD3JIRB7OdaQtIs/view?usp=drive_link

## Aset dan Sumber

- Paket dari pub.dev sebagaimana tabel di atas
- Ikon aplikasi: Ikon aplikasi dibuat dengan bantuan AI (Claude), kemudian dipasang dengan flutter_launcher_icons
- Alat bantu AI: Alat bantu AI (Claude) dipakai untuk membantu penulisan sebagian kode; rinciannya ada di lampiran laporan

## Keterbatasan

- Data tersimpan lokal di HP (SQLite), tidak sinkron antar perangkat dan tidak butuh internet
- Belum ada login/multi-pengguna
- Laporan bulanan otomatis (export Word/CSV) belum tersedia
- Fitur Scan QR masih placeholder
- Kondisi aset yang ditampilkan adalah kondisi terkini (belum ada riwayat perubahan kondisi per bulan)
```

---
