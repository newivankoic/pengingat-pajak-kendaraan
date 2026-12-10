/// Logika hitung pajak kendaraan. Pure Dart: tidak boleh import Flutter,
/// supaya bisa dites dengan unit test biasa dan mudah dijelaskan.
///
/// Tarif di sini angka latihan untuk UAS, bukan tarif resmi.
library;

import '../models/vehicle.dart';
import 'date_utils.dart';

class TaxRules {
  static const int swdklljMotor = 35000;
  static const int swdklljMobil = 143000;
  static const int finePercentPerMonth = 2;
  static const int maxLateMonths = 24;
  static const int reminderDays = 30;

  /// Tarif PKB dalam basis poin (1% = 100 bp) supaya hitungan tetap integer.
  static int pkbRateBp(int ownershipOrder) {
    if (ownershipOrder < 1) {
      throw ArgumentError.value(ownershipOrder, 'ownershipOrder', 'minimal 1');
    }
    if (ownershipOrder == 1) return 150; // 1,5%
    if (ownershipOrder == 2) return 200; // 2%
    return 250; // 2,5% untuk ketiga dst.
  }
}

/// Bagi lalu bulatkan ke rupiah terdekat (setengah ke atas). Input >= 0.
int _roundDiv(int numerator, int denominator) => (numerator + denominator ~/ 2) ~/ denominator;

/// PKB = NJKB x tarif, dibulatkan ke rupiah terdekat.
int calculatePkb({required int njkb, required int ownershipOrder}) {
  if (njkb <= 0) throw ArgumentError.value(njkb, 'njkb', 'harus > 0');
  return _roundDiv(njkb * TaxRules.pkbRateBp(ownershipOrder), 10000);
}

int swdklljFor(VehicleType type) => type == VehicleType.motor ? TaxRules.swdklljMotor : TaxRules.swdklljMobil;

/// Jumlah bulan terlambat. Bayar tepat di tanggal jatuh tempo = 0.
/// Sisa hari dihitung satu bulan penuh. Maksimal 24 bulan.
int lateMonths({required DateTime dueDate, required DateTime payDate}) {
  final due = dateOnly(dueDate);
  final pay = dateOnly(payDate);
  if (!pay.isAfter(due)) return 0;
  var months = 0;
  while (!addMonths(due, months + 1).isAfter(pay)) {
    months++;
  }
  if (addMonths(due, months).isBefore(pay)) months++; // sisa hari = 1 bulan
  return months > TaxRules.maxLateMonths ? TaxRules.maxLateMonths : months;
}

/// Denda = 2% x PKB x bulan terlambat, dibulatkan ke rupiah terdekat.
/// SWDKLLJ tidak kena denda (asumsi PM).
int calculateFine({required int pkb, required int lateMonths}) =>
    _roundDiv(pkb * TaxRules.finePercentPerMonth * lateMonths, 100);

/// Rincian untuk layar Detail. Menyertakan tarif dan bulan telat supaya UI
/// bisa menampilkan rumus per baris ("NJKB x 2%", "2% x PKB x 3 bulan").
class TaxBreakdown {
  final int njkb;
  final int pkbRateBp; // 150 = 1,5%
  final int pkb;
  final int swdkllj;
  final int lateMonths;
  final int finePercentPerMonth;
  final int fine;
  int get total => pkb + swdkllj + fine;
  bool get isLate => lateMonths > 0;

  /// Tarif sebagai teks Indonesia, contoh "1,5%" atau "2%".
  String get pkbRateLabel {
    final whole = pkbRateBp ~/ 100;
    final frac = pkbRateBp % 100;
    if (frac == 0) return '$whole%';
    final fracText = frac % 10 == 0 ? '${frac ~/ 10}' : frac.toString().padLeft(2, '0');
    return '$whole,$fracText%';
  }

  const TaxBreakdown({
    required this.njkb,
    required this.pkbRateBp,
    required this.pkb,
    required this.swdkllj,
    required this.lateMonths,
    required this.finePercentPerMonth,
    required this.fine,
  });
}

/// Rincian lengkap untuk satu kendaraan jika dibayar pada [payDate].
TaxBreakdown breakdownFor(Vehicle v, DateTime payDate) {
  final pkb = calculatePkb(njkb: v.njkb, ownershipOrder: v.ownershipOrder);
  final months = lateMonths(dueDate: v.dueDate, payDate: payDate);
  return TaxBreakdown(
    njkb: v.njkb,
    pkbRateBp: TaxRules.pkbRateBp(v.ownershipOrder),
    pkb: pkb,
    swdkllj: swdklljFor(v.type),
    lateMonths: months,
    finePercentPerMonth: TaxRules.finePercentPerMonth,
    fine: calculateFine(pkb: pkb, lateMonths: months),
  );
}

enum DueStatus { aman, segera, hariIni, terlambat }

/// Status untuk badge di daftar kendaraan dan pengingat.
/// "segera" = 1 sampai 30 hari lagi.
DueStatus dueStatus({required DateTime dueDate, required DateTime today}) {
  final days = daysBetween(today, dueDate);
  if (days < 0) return DueStatus.terlambat;
  if (days == 0) return DueStatus.hariIni;
  if (days <= TaxRules.reminderDays) return DueStatus.segera;
  return DueStatus.aman;
}

/// Tanggal pengingat dijadwalkan: 30 hari sebelum jatuh tempo.
DateTime reminderDate(DateTime dueDate) => dateOnly(dueDate).subtract(const Duration(days: TaxRules.reminderDays));

/// Jatuh tempo berikutnya setelah dibayar: maju 1 tahun di bulan yang sama.
/// [anchorDay] = tanggal asli pilihan pengguna. Bila tanggal itu tidak ada di bulan
/// tujuan, dijepit ke hari terakhir (29 Feb -> 28 Feb di tahun bukan kabisat),
/// lalu kembali ke 29 Feb saat tahun kabisat.
DateTime nextDueDate(DateTime dueDate, {int? anchorDay}) {
  final d = dateOnly(dueDate);
  final year = d.year + 1;
  final lastDay = DateTime(year, d.month + 1, 0).day;
  final want = anchorDay ?? d.day;
  return DateTime(year, d.month, want > lastDay ? lastDay : want);
}
