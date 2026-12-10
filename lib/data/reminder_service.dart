import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../format.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';

/// Notifikasi lokal terjadwal (inexact, sekitar jam 08.00) untuk H-30, H-7,
/// H-1, dan hari H. Tanpa izin exact alarm.
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Hari sebelum jatuh tempo. H-30 adalah pengingat wajib dari soal UAS.
  static const offsets = [TaxRules.reminderDays, 7, 1, 0];
  static const _hour = 8;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'jatuh_tempo',
      'Pengingat jatuh tempo',
      channelDescription: 'Pengingat pajak kendaraan sebelum jatuh tempo',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Memicu dialog izin POST_NOTIFICATIONS (Android 13+). Android 12 ke bawah langsung true.
  Future<bool> requestPermission() async => await _android?.requestNotificationsPermission() ?? false;

  Future<bool> isEnabled() async => await _android?.areNotificationsEnabled() ?? false;

  int _id(Vehicle v, int i) => v.notificationId * 10 + i;

  Future<void> schedule(Vehicle v) async {
    final now = tz.TZDateTime.now(tz.local);
    final b = breakdownFor(v, v.dueDate);
    for (var i = 0; i < offsets.length; i++) {
      final day = dateOnly(v.dueDate).subtract(Duration(days: offsets[i]));
      final at = tz.TZDateTime(tz.local, day.year, day.month, day.day, _hour);
      if (!at.isAfter(now)) continue; // sudah lewat: cukup banner
      final when = offsets[i] == 0 ? 'hari ini' : '${offsets[i]} hari lagi';
      await _plugin.zonedSchedule(
        id: _id(v, i),
        title: 'Pajak ${v.plateNumber} jatuh tempo $when',
        body: 'Jatuh tempo ${shortDate(v.dueDate)}. Siapkan ${rupiah(b.total)}.',
        scheduledDate: at,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: v.id,
      );
    }
  }

  Future<void> cancel(Vehicle v) async {
    for (var i = 0; i < offsets.length; i++) {
      await _plugin.cancel(id: _id(v, i));
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}
