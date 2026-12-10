import 'package:hive_ce/hive.dart';

import '../models/payment.dart';

abstract class PaymentRepository {
  /// Terbaru di atas.
  List<Payment> paymentsFor(String vehicleId);
  List<Payment> getAll();
  Future<void> save(Payment p);
  Future<void> deleteForVehicle(String vehicleId);
}

class HivePaymentRepository implements PaymentRepository {
  HivePaymentRepository(this._box);

  final Box<dynamic> _box;

  @override
  List<Payment> getAll() =>
      _box.values.map((e) => Payment.fromMap(Map<String, dynamic>.from(e as Map))).toList()
        ..sort((a, b) => b.paidAt.compareTo(a.paidAt));

  @override
  List<Payment> paymentsFor(String vehicleId) => getAll().where((p) => p.vehicleId == vehicleId).toList();

  @override
  Future<void> save(Payment p) => _box.put(p.id, p.toMap());

  @override
  Future<void> deleteForVehicle(String vehicleId) async {
    final keys = paymentsFor(vehicleId).map((p) => p.id).toList();
    await _box.deleteAll(keys);
  }
}
