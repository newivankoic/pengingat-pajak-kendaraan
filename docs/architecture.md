# Arsitektur: pengingat-pajak-kendaraan (T2 v3, Android saja, untuk Gerbang 1)

Flutter, target Android saja (APK dipasang di HP). Data lokal, tanpa backend.
Tarif yang dipakai adalah angka latihan UAS.

## 1. Struktur folder (sengaja datar supaya mudah dijelaskan ke dosen)

```
pengingat-pajak-kendaraan/
├─ design/                       # milik UI/UX Designer
├─ docs/architecture.md
├─ lib/
│  ├─ main.dart                  # init Hive + ReminderService, lalu runApp
│  ├─ app.dart                   # MaterialApp, tema, rute
│  ├─ models/
│  │  ├─ vehicle.dart            # Vehicle, VehicleType
│  │  └─ payment.dart            # Payment (snapshot nominal saat bayar)
│  ├─ services/                  # PURE DART, tanpa import Flutter
│  │  ├─ tax_calculator.dart     # PKB, SWDKLLJ, denda, status, pengingat
│  │  └─ date_utils.dart         # addMonths (jepit akhir bulan), daysBetween
│  ├─ data/
│  │  ├─ vehicle_repository.dart # interface + implementasi (menunggu T1)
│  │  ├─ payment_repository.dart
│  │  ├─ photo_store.dart        # salin foto STNK ke folder dokumen app
│  │  └─ reminder_service.dart   # notifikasi terjadwal (flutter_local_notifications)
│  ├─ screens/
│  │  ├─ vehicle_list_screen.dart      # daftar + badge status jatuh tempo
│  │  ├─ vehicle_form_screen.dart      # tambah/ubah kendaraan
│  │  ├─ vehicle_detail_screen.dart    # rincian PKB, SWDKLLJ, denda, total
│  │  ├─ payment_form_screen.dart      # catat pembayaran
│  │  └─ payment_history_screen.dart
│  └─ widgets/                   # DueBanner, DueStatusBadge, RupiahText, TaxBreakdownCard, EmptyState
├─ test/
│  ├─ tax_calculator_test.dart   # 4 contoh uji wajib + kasus tepi (sudah hijau)
│  └─ models_test.dart           # toMap/fromMap bolak-balik (dibuat Builder)
├─ pubspec.yaml · analysis_options.yaml · .gitignore · README.md
```

## 2. Aturan lapisan

screens/widgets → data (repository, foto, pengingat) → services (hitung) + models

- `services/` dan `models/` tidak boleh import `package:flutter`. Karena itu logika hitung bisa dites dan dibuktikan terpisah dari UI.
- Screen tidak menghitung sendiri. Semua angka diambil dari `breakdownFor()`.
- Screen tidak tahu storage yang dipakai, cukup lewat repository. Kalau hasil T1 mengubah pilihan storage, yang berubah hanya `data/`.
- State management cukup `setState` + repository, tanpa Provider/Bloc, supaya tetap sederhana. Bisa ditambah kalau dosen meminta.

## 3. Model data

Vehicle:
- `id`, `plateNumber` (disimpan huruf besar), `type` (motor/mobil)
- `njkb` (int rupiah > 0), `ownershipOrder` (>= 1)
- `dueDate` (tanggal saja), `stnkPhotoRef?`, `notificationId`, `createdAt`

Payment, nominalnya disimpan sebagai snapshot saat bayar sehingga riwayat tidak berubah kalau kendaraan diedit:
- `id`, `vehicleId`, `paidAt`, `dueDateCovered`
- `pkb`, `swdkllj`, `lateMonths`, `fine`, `total`

Alur catat bayar:
1. hitung `breakdownFor(vehicle, paidAt)`
2. simpan Payment
3. `vehicle.dueDate = nextDueDate(dueDate)`
4. jadwalkan ulang pengingat

## 4. Aturan hitung (sudah diimplementasi di `services/tax_calculator.dart`)

| Fungsi | Aturan |
|---|---|
| `calculatePkb` | NJKB × 1,5% / 2% / 2,5% (kepemilikan 1 / 2 / 3+), integer basis poin, dibulatkan ke rupiah terdekat |
| `swdklljFor` | motor 35.000, mobil 143.000, tidak kena denda |
| `lateMonths` | 0 jika bayar ≤ jatuh tempo; bulan penuh + sisa hari dihitung 1 bulan; maks 24; jam diabaikan |
| `calculateFine` | 2% × PKB × bulan terlambat, dibulatkan |
| `dueStatus` | aman (>30 hari), segera (1–30), hariIni, terlambat |
| `reminderDate` | 30 hari sebelum jatuh tempo |
| `nextDueDate` | maju 12 bulan; 29 Feb → 28 Feb |

Hasil unit test: 23 tes hijau dengan Dart SDK 3.14.3. Cakupannya:
- 4 contoh uji wajib dari brief
- kepemilikan ke-3 dan ke-5, SWDKLLJ mobil, pembulatan
- input 0, negatif, dan kepemilikan 0 ditolak
- bayar tepat di tanggal jatuh tempo, lewat 1 hari, tepat 1 bulan, lewat 1 bulan + 1 hari
- lewat lebih dari 24 bulan (dibatasi 24)
- jatuh tempo 31 Januari (bulan Februari pendek)
- batas 30 dan 31 hari untuk status pengingat
- tanggal 29 Februari

Di proyek Flutter, ganti `package:test` dengan `flutter_test`. Isi tesnya tidak berubah.

## 5. Lapisan data (Android saja: hive_ce, image_picker, path_provider, flutter_local_notifications)

Proyek dibuat dengan `flutter create --platforms=android`, jadi tidak ada folder `windows/` maupun `web/`.

### Storage: hive_ce tanpa code generation
Box yang dipakai:
- `vehicles`: Map dari `Vehicle.toMap()`, key = `id`
- `payments`: Map dari `Payment.toMap()`, key = `id`
- `settings`: `nextNotificationId`

Data disimpan sebagai Map lewat `toMap`/`fromMap`, tanpa TypeAdapter atau build_runner. Hive diinisialisasi di `main.dart` sesuai docs hive_ce untuk Flutter.

```dart
abstract class VehicleRepository {
  List<Vehicle> getAll();            // diurutkan dari jatuh tempo terdekat
  Vehicle? getById(String id);
  Future<void> save(Vehicle v);
  Future<void> delete(String id);    // ikut menghapus payments + foto + pengingat
}
abstract class PaymentRepository {
  List<Payment> paymentsFor(String vehicleId); // terbaru di atas
  Future<void> save(Payment p);
}
```
Interface ini tetap dipertahankan walaupun hanya ada satu implementasi Hive, supaya screen tidak bergantung langsung ke Hive dan bagian ini mudah dijelaskan.

### Foto STNK: file di folder dokumen aplikasi
```dart
class PhotoStore {
  Future<String> save(String vehicleId, XFile picked); // -> path relatif
  File resolve(String relativePath);                   // untuk Image.file
  Future<void> delete(String relativePath);
}
```
- Sumber foto dari kamera atau galeri: `pickImage(source: ..., maxWidth: 1280, imageQuality: 70)`.
- File hasil image_picker ada di cache yang sifatnya sementara, jadi disalin ke `getApplicationDocumentsDirectory()/stnk/<vehicleId>_<timestamp>.jpg`.
- Yang disimpan di `Vehicle.stnkPhotoRef` adalah **path relatif** `stnk/<vehicleId>_<timestamp>.jpg`, bukan path absolut. Path absolut digabung saat dibaca, supaya tetap aman kalau lokasi folder aplikasi berubah.
- Timestamp di nama file mencegah gambar lama tertahan di cache `Image.file` setelah foto diganti.
- Ganti foto berarti file lama dihapus. Hapus kendaraan berarti fotonya ikut dihapus.

### Pengingat
```dart
class ReminderService {
  Future<void> init();                // minta izin notifikasi (Android 13+)
  Future<void> schedule(Vehicle v);   // di reminderDate(v.dueDate) sekitar jam 08:00
  Future<void> cancel(Vehicle v);
}
```
- Jadwal *inexact*, jadi tidak perlu izin exact alarm. Kalau `reminderDate` sudah lewat, tidak dijadwalkan, cukup banner.
- Dipanggil ulang setelah tambah kendaraan, ubah jatuh tempo, catat bayar, dan hapus kendaraan (cancel).
- `Vehicle.notificationId` (int dari `settings.nextNotificationId`) dipakai sebagai ID notifikasi. ID tidak boleh pakai `String.hashCode`, karena nilainya tidak dijamin sama antar-run.
- **Banner jatuh tempo** (`widgets/due_banner.dart`) tetap ada sebagai cadangan kalau izin notifikasi ditolak. Isinya kendaraan dengan `dueStatus` segera, hariIni, atau terlambat, dihitung ulang setiap aplikasi dibuka.

### Rincian untuk layar Detail
`breakdownFor()` mengembalikan `TaxBreakdown` lengkap: `njkb`, `pkbRateBp` + `pkbRateLabel` ("1,5%", "2%", "2,5%"), `pkb`, `swdkllj`, `lateMonths`, `finePercentPerMonth`, `fine`, `total`, dan `isLate`. Dengan begitu UI bisa menulis rumus per baris tanpa menghitung sendiri.

## 6. Konvensi

- File `snake_case.dart`, class `PascalCase`, teks UI bahasa Indonesia, identifier bahasa Inggris.
- Uang selalu `int` rupiah, tidak pernah `double`. Format tampilan memakai `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0)` dari `intl`.
- Validasi input di form:
  - nomor polisi wajib diisi
  - NJKB > 0
  - kepemilikan >= 1
  - tanggal wajib diisi
- Fungsi hitung tetap melempar `ArgumentError` sebagai pengaman.
- Ukuran file sekitar 200 baris paling banyak, dan widget yang berulang dipindah ke `widgets/`.
- `flutter analyze` harus bersih. Sebelum commit wajib `flutter test`.
- Git: `main` + `feat/<nama>`, Conventional Commits. `.gitignore` standar Flutter ditambah `*.jks`, `key.properties`, `.env*`.

## Batasan yang sudah diketahui

- **Jatuh tempo 29 Februari (tingkat Rendah, sengaja tidak diubah).** Setelah dibayar, jatuh tempo maju 1 tahun
  dengan `addMonths(..., 12)`, jadi 29 Feb 2028 menjadi 28 Feb 2029. Karena tanggal asli tidak disimpan, tahun
  berikutnya tetap 28 Feb dan tidak kembali ke 29 Feb di tahun kabisat (2032). Memperbaikinya butuh field baru di
  model (mis. `originalDueDay`). Diputuskan tim 11 Des 2026: dicatat saja karena kasusnya sangat jarang dan
  menambah field menjelang UAS lebih berisiko daripada manfaatnya. Pengguna bisa mengoreksi tanggal lewat Ubah kendaraan.
