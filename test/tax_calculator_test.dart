import 'package:flutter_test/flutter_test.dart';
import 'package:pengingat_pajak_kendaraan/models/vehicle.dart';
import 'package:pengingat_pajak_kendaraan/services/date_utils.dart';
import 'package:pengingat_pajak_kendaraan/services/tax_calculator.dart';

void main() {
  group('Contoh uji wajib dari brief', () {
    test('Motor NJKB 20 juta, kepemilikan 1: PKB 300.000, total 335.000', () {
      final v = Vehicle(
        id: 'v1',
        plateNumber: 'B 1234 XYZ',
        type: VehicleType.motor,
        njkb: 20000000,
        ownershipOrder: 1,
        dueDate: DateTime(2026, 12, 10),
        notificationId: 1,
        createdAt: DateTime(2026, 1, 1),
      );
      final b = breakdownFor(v, DateTime(2026, 12, 10));
      expect(b.pkb, 300000);
      expect(b.swdkllj, 35000);
      expect(b.fine, 0);
      expect(b.total, 335000);
    });

    test('Motor yang sama, kepemilikan 2: PKB 400.000', () {
      expect(calculatePkb(njkb: 20000000, ownershipOrder: 2), 400000);
    });

    test('PKB 300.000 terlambat 3 bulan: denda 18.000', () {
      final m = lateMonths(dueDate: DateTime(2026, 1, 10), payDate: DateTime(2026, 4, 10));
      expect(m, 3);
      expect(calculateFine(pkb: 300000, lateMonths: m), 18000);
    });

    test('PKB 300.000 terlambat 10 hari: dihitung 1 bulan, denda 6.000', () {
      final m = lateMonths(dueDate: DateTime(2026, 1, 10), payDate: DateTime(2026, 1, 20));
      expect(m, 1);
      expect(calculateFine(pkb: 300000, lateMonths: m), 6000);
    });
  });

  group('Rincian untuk layar Detail', () {
    Vehicle motor(int order, DateTime due) => Vehicle(
      id: 'v',
      plateNumber: 'D 1834 AFR',
      type: VehicleType.motor,
      njkb: 20000000,
      ownershipOrder: order,
      dueDate: due,
      notificationId: 2,
      createdAt: DateTime(2026, 1, 1),
    );
    test('tarif dan bulan telat ikut dikembalikan', () {
      final b = breakdownFor(motor(1, DateTime(2026, 1, 10)), DateTime(2026, 4, 10));
      expect(b.pkbRateBp, 150);
      expect(b.pkbRateLabel, '1,5%');
      expect(b.lateMonths, 3);
      expect(b.finePercentPerMonth, 2);
      expect(b.fine, 18000);
      expect(b.total, 300000 + 35000 + 18000);
      expect(b.isLate, isTrue);
    });
    test('label tarif 2% dan 2,5%', () {
      expect(breakdownFor(motor(2, DateTime(2026, 1, 10)), DateTime(2026, 1, 1)).pkbRateLabel, '2%');
      expect(breakdownFor(motor(3, DateTime(2026, 1, 10)), DateTime(2026, 1, 1)).pkbRateLabel, '2,5%');
    });
  });

  group('Tarif PKB', () {
    test('kepemilikan 3 dan 5 memakai 2,5%', () {
      expect(calculatePkb(njkb: 20000000, ownershipOrder: 3), 500000);
      expect(calculatePkb(njkb: 20000000, ownershipOrder: 5), 500000);
    });
    test('mobil memakai SWDKLLJ 143.000', () {
      expect(swdklljFor(VehicleType.mobil), 143000);
    });
    test('pembulatan ke rupiah terdekat', () {
      // 1.234.567 x 1,5% = 18.518,505 -> 18.519
      expect(calculatePkb(njkb: 1234567, ownershipOrder: 1), 18519);
      // 1.000.033 x 1,5% = 15.000,495 -> 15.000
      expect(calculatePkb(njkb: 1000033, ownershipOrder: 1), 15000);
    });
    test('input tidak valid ditolak', () {
      expect(() => calculatePkb(njkb: 0, ownershipOrder: 1), throwsArgumentError);
      expect(() => calculatePkb(njkb: -5, ownershipOrder: 1), throwsArgumentError);
      expect(() => calculatePkb(njkb: 1000, ownershipOrder: 0), throwsArgumentError);
    });
  });

  group('Bulan terlambat', () {
    final due = DateTime(2026, 1, 10);
    test('bayar sebelum jatuh tempo: 0', () {
      expect(lateMonths(dueDate: due, payDate: DateTime(2026, 1, 1)), 0);
    });
    test('tepat di tanggal jatuh tempo: 0', () {
      expect(lateMonths(dueDate: due, payDate: due), 0);
    });
    test('lewat 1 hari: 1 bulan', () {
      expect(lateMonths(dueDate: due, payDate: DateTime(2026, 1, 11)), 1);
    });
    test('tepat 1 bulan: 1, lewat 1 hari lagi: 2', () {
      expect(lateMonths(dueDate: due, payDate: DateTime(2026, 2, 10)), 1);
      expect(lateMonths(dueDate: due, payDate: DateTime(2026, 2, 11)), 2);
    });
    test('jam pada tanggal bayar diabaikan', () {
      expect(lateMonths(dueDate: due, payDate: DateTime(2026, 1, 10, 23, 59)), 0);
    });
    test('lebih dari 24 bulan dibatasi 24', () {
      expect(lateMonths(dueDate: due, payDate: DateTime(2028, 1, 10)), 24);
      expect(lateMonths(dueDate: due, payDate: DateTime(2030, 6, 1)), 24);
      expect(calculateFine(pkb: 300000, lateMonths: 24), 144000);
    });
    test('jatuh tempo 31 Jan, bayar 28 Feb (bukan kabisat): 1 bulan', () {
      expect(lateMonths(dueDate: DateTime(2026, 1, 31), payDate: DateTime(2026, 2, 28)), 1);
      expect(lateMonths(dueDate: DateTime(2026, 1, 31), payDate: DateTime(2026, 3, 1)), 2);
    });
  });

  group('Status dan pengingat', () {
    final due = DateTime(2026, 12, 31);
    test('31 hari lagi: aman', () {
      expect(dueStatus(dueDate: due, today: DateTime(2026, 11, 30)), DueStatus.aman);
    });
    test('tepat 30 hari lagi: segera', () {
      expect(dueStatus(dueDate: due, today: DateTime(2026, 12, 1)), DueStatus.segera);
    });
    test('hari ini: hariIni, besoknya: terlambat', () {
      expect(dueStatus(dueDate: due, today: due), DueStatus.hariIni);
      expect(dueStatus(dueDate: due, today: DateTime(2027, 1, 1)), DueStatus.terlambat);
    });
    test('tanggal pengingat 30 hari sebelum jatuh tempo', () {
      expect(reminderDate(due), DateTime(2026, 12, 1));
    });
    test('jatuh tempo maju 1 tahun, 29 Feb menjadi 28 Feb', () {
      expect(nextDueDate(DateTime(2026, 3, 15)), DateTime(2027, 3, 15));
      expect(nextDueDate(DateTime(2028, 2, 29)), DateTime(2029, 2, 28));
    });
    test('29 Feb dibayar 4 tahun berturut-turut kembali ke 29 Feb', () {
      var due = DateTime(2028, 2, 29);
      final seen = <DateTime>[];
      for (var i = 0; i < 4; i++) {
        due = nextDueDate(due, anchorDay: 29);
        seen.add(due);
      }
      expect(seen, [DateTime(2029, 2, 28), DateTime(2030, 2, 28), DateTime(2031, 2, 28), DateTime(2032, 2, 29)]);
    });
    test('tanggal 31 tetap 31 setiap tahun', () {
      expect(nextDueDate(DateTime(2026, 1, 31), anchorDay: 31), DateTime(2027, 1, 31));
    });
    test('addMonths menjepit ke akhir bulan', () {
      expect(addMonths(DateTime(2028, 1, 31), 1), DateTime(2028, 2, 29));
      expect(addMonths(DateTime(2026, 11, 30), 3), DateTime(2027, 2, 28));
    });
  });
}
