import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/payment.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import 'payment_repository.dart';
import 'photo_store.dart';
import 'reminder_service.dart';
import 'settings_store.dart';
import 'vehicle_repository.dart';

/// Wadah semua layanan data + aksi yang menyentuh lebih dari satu repository.
/// [changes] naik setiap data berubah supaya tab lain ikut memuat ulang.
class AppServices {
  AppServices._(this.vehicles, this.payments, this.photos, this.reminders, this.settings);

  static late AppServices instance;

  final VehicleRepository vehicles;
  final PaymentRepository payments;
  final PhotoStore photos;
  final ReminderService reminders;
  final SettingsStore settings;
  final ValueNotifier<int> changes = ValueNotifier(0);

  static Future<void> init() async {
    await Hive.initFlutter();
    final vBox = await Hive.openBox<dynamic>('vehicles');
    final pBox = await Hive.openBox<dynamic>('payments');
    final sBox = await Hive.openBox<dynamic>('settings');
    final photos = PhotoStore();
    await photos.init();
    final reminders = ReminderService();
    await reminders.init();
    instance = AppServices._(
      HiveVehicleRepository(vBox, sBox),
      HivePaymentRepository(pBox),
      photos,
      reminders,
      SettingsStore(sBox),
    );
  }

  void _notify() => changes.value++;

  Future<void> saveVehicle(Vehicle v) async {
    await vehicles.save(v);
    await _reschedule(v);
    _notify();
  }

  Future<void> deleteVehicle(Vehicle v) async {
    await reminders.cancel(v);
    await payments.deleteForVehicle(v.id);
    await photos.delete(v.stnkPhotoRef);
    await vehicles.delete(v.id);
    _notify();
  }

  /// Catat bayar: snapshot nominal, lalu jatuh tempo maju 1 tahun.
  Future<(Payment, Vehicle)> recordPayment(Vehicle v, DateTime paidAt) async {
    final b = breakdownFor(v, paidAt);
    final p = Payment(
      id: '${v.id}_${DateTime.now().microsecondsSinceEpoch}',
      vehicleId: v.id,
      paidAt: dateOnly(paidAt),
      dueDateCovered: v.dueDate,
      pkb: b.pkb,
      swdkllj: b.swdkllj,
      lateMonths: b.lateMonths,
      fine: b.fine,
      total: b.total,
    );
    await payments.save(p);
    final updated = v.copyWith(dueDate: nextDueDate(v.dueDate, anchorDay: v.dueDay));
    await vehicles.save(updated);
    await _reschedule(updated);
    _notify();
    return (p, updated);
  }

  Future<void> _reschedule(Vehicle v) async {
    await reminders.cancel(v);
    if (settings.notificationsOn) await reminders.schedule(v);
  }

  Future<void> rescheduleAll() async {
    for (final v in vehicles.getAll()) {
      await _reschedule(v);
    }
  }

  Future<void> cancelAll() => reminders.cancelAll();
}
