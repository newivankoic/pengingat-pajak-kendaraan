import 'app_services.dart';

/// Hasil menyalakan pengingat notifikasi.
enum ToggleResult { on, off, denied }

/// Izin notifikasi diminta saat toggle dinyalakan (pertama kali atau setelah
/// dimatikan). Bila ditolak, pengingat tetap tampil sebagai banner.
Future<ToggleResult> setNotifications(bool on) async {
  final s = AppServices.instance;
  if (!on) {
    await s.settings.setNotificationsOn(false);
    await s.cancelAll();
    s.changes.value++;
    return ToggleResult.off;
  }
  final granted = await s.reminders.requestPermission();
  if (!granted) {
    await s.settings.setNotificationsOn(false);
    s.changes.value++;
    return ToggleResult.denied;
  }
  await s.settings.setNotificationsOn(true);
  await s.rescheduleAll();
  s.changes.value++;
  return ToggleResult.on;
}

/// True bila izin notifikasi dicabut lewat Setelan saat toggle masih ON.
bool permissionRevoked = false;

/// Samakan toggle dengan izin sistem. Dipanggil saat app dibuka/kembali ke depan.
Future<void> syncNotificationPermission() async {
  final s = AppServices.instance;
  if (!s.settings.notificationsOn) return;
  if (await s.reminders.isEnabled()) return;
  permissionRevoked = true;
  await s.settings.setNotificationsOn(false);
  await s.cancelAll();
  s.changes.value++;
}

const deniedMessage = 'Pengingat tetap muncul sebagai banner saat aplikasi dibuka.';
