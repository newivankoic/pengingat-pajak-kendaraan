import 'package:flutter_test/flutter_test.dart';
import 'package:pengingat_pajak_kendaraan/models/payment.dart';
import 'package:pengingat_pajak_kendaraan/models/vehicle.dart';

void main() {
  test('Vehicle toMap/fromMap bolak-balik', () {
    final v = Vehicle(
      id: 'v1',
      plateNumber: 'B 4721 KJT',
      type: VehicleType.mobil,
      njkb: 150000000,
      ownershipOrder: 2,
      dueDate: DateTime(2026, 10, 3),
      stnkPhotoRef: 'stnk/v1_1.jpg',
      notificationId: 7,
      createdAt: DateTime(2026, 1, 1, 9, 30),
    );
    final r = Vehicle.fromMap(Map<String, dynamic>.from(v.toMap()));
    expect(r.toMap(), v.toMap());
    expect(r.dueDate, DateTime(2026, 10, 3));
    expect(r.type, VehicleType.mobil);
  });

  test('Vehicle tanpa foto tetap terbaca', () {
    final m = {
      'id': 'v2',
      'plateNumber': 'AB 5512 XM',
      'type': 'motor',
      'njkb': 12500000,
      'ownershipOrder': 3,
      'dueDate': '2027-08-22',
      'stnkPhotoRef': null,
      'notificationId': 2,
      'createdAt': '2026-01-01T00:00:00.000',
    };
    expect(Vehicle.fromMap(m).stnkPhotoRef, isNull);
  });

  test('Payment toMap/fromMap bolak-balik', () {
    final p = Payment(
      id: 'p1',
      vehicleId: 'v1',
      paidAt: DateTime(2026, 12, 10),
      dueDateCovered: DateTime(2026, 10, 3),
      pkb: 3000000,
      swdkllj: 143000,
      lateMonths: 3,
      fine: 180000,
      total: 3323000,
    );
    expect(Payment.fromMap(p.toMap()).toMap(), p.toMap());
  });
}
