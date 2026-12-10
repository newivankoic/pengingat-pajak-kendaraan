import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pengingat_pajak_kendaraan/data/payment_repository.dart';
import 'package:pengingat_pajak_kendaraan/models/payment.dart';
import 'package:pengingat_pajak_kendaraan/models/vehicle.dart';
import 'package:pengingat_pajak_kendaraan/screens/vehicle_form_screen.dart';
import 'package:pengingat_pajak_kendaraan/services/tax_calculator.dart';
import 'package:pengingat_pajak_kendaraan/widgets/photo_picker_row.dart';

Payment _p(String id, DateTime paidAt) => Payment(
  id: id,
  vehicleId: id.split('_').first,
  paidAt: paidAt,
  dueDateCovered: paidAt,
  pkb: 1,
  swdkllj: 1,
  lateMonths: 0,
  fine: 0,
  total: 2,
);

void main() {
  test('dua pembayaran di hari sama: yang dicatat terakhir tampil paling atas', () async {
    final dir = await Directory.systemTemp.createTemp('hive_t5');
    Hive.init(dir.path);
    final box = await Hive.openBox<dynamic>('payments_t5');
    final repo = HivePaymentRepository(box);
    final day = DateTime(2026, 12, 10);
    await repo.save(_p('b_200', day));
    await repo.save(_p('a_100', day));
    await repo.save(_p('a_300', day));
    await repo.save(_p('a_50', DateTime(2026, 12, 9)));
    expect(repo.getAll().map((p) => p.id).toList(), ['a_300', 'b_200', 'a_100', 'a_50']);
    await box.close();
    await dir.delete(recursive: true);
  });

  test('pesan error foto sesuai penyebab', () {
    expect(
      PhotoPickerRow.pickErrorMessage(PlatformException(code: 'camera_access_denied'), ImageSource.camera),
      contains('Izin kamera'),
    );
    expect(
      PhotoPickerRow.pickErrorMessage(PlatformException(code: 'photo_access_denied'), ImageSource.gallery),
      contains('Izin galeri'),
    );
    expect(PhotoPickerRow.pickErrorMessage(Exception('x'), ImageSource.camera), 'Gagal mengambil foto. Coba lagi.');
  });

  group('NJKB di form kendaraan', () {
    test('di atas batas ditolak', () {
      expect(validateNjkb(100000000001), isNotNull);
      expect(validateNjkb(999999999999), isNotNull);
    });
    test('nol ditolak, batas maksimal dan nilai wajar diterima', () {
      expect(validateNjkb(0), isNotNull);
      expect(validateNjkb(100000000000), isNull);
      expect(validateNjkb(20000000), isNull);
    });
    test('PKB di batas maksimal tetap positif', () {
      expect(calculatePkb(njkb: 100000000000, ownershipOrder: 3), greaterThan(0));
    });
  });

  test('Vehicle menyimpan dueDay; data lama tanpa dueDay memakai hari dari dueDate', () {
    final v = Vehicle(
      id: 'x',
      plateNumber: 'B 1 A',
      type: VehicleType.motor,
      njkb: 1,
      ownershipOrder: 1,
      dueDate: DateTime(2029, 2, 28),
      notificationId: 1,
      createdAt: DateTime(2026),
      dueDay: 29,
    );
    final back = Vehicle.fromMap(v.toMap());
    expect(back.dueDay, 29);
    expect(back.copyWith(dueDate: DateTime(2030, 2, 28)).dueDay, 29);
    final old = v.toMap()..remove('dueDay');
    expect(Vehicle.fromMap(old).dueDay, 28);
  });
}
