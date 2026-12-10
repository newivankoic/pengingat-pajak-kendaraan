# Pengingat Pajak Kendaraan

UAS Pemrograman Mobile. Flutter, khusus Android, data lokal (hive_ce), tanpa backend.
Tarif yang dipakai adalah angka latihan UAS, bukan tarif resmi.

## Fitur
- Data kendaraan (nopol, motor/mobil, NJKB, kepemilikan ke-, jatuh tempo): tambah, ubah, hapus.
- PKB = NJKB × 1,5% / 2% / 2,5%; SWDKLLJ Rp35.000 (motor) / Rp143.000 (mobil), tidak kena denda.
- Denda 2% × PKB per bulan telat (sisa hari = 1 bulan, maks 24 bulan).
- Pengingat: notifikasi lokal inexact ~08.00 pada H-30 (plus H-7, H-1, hari H) dan banner di layar Daftar.
  Izin notifikasi diminta saat toggle dinyalakan (layar buka pertama atau tab Pengingat).
- Riwayat pembayaran menyimpan snapshot nominal; setelah bayar, jatuh tempo maju 1 tahun.
- Foto STNK dari kamera/galeri, disalin ke folder dokumen aplikasi (path_provider), disimpan path relatifnya.

## Menjalankan
```
flutter pub get
flutter test
flutter analyze
flutter build apk --debug   # hasil: build/app/outputs/flutter-apk/app-debug.apk
```
Struktur folder dan aturan lapisan: `docs/architecture.md`. Desain: `design/design-spec.md`.
