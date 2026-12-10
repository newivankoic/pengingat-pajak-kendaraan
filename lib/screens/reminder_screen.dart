import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../data/notification_toggle.dart';
import '../format.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/plate.dart';
import 'vehicle_list_screen.dart';

/// Layar 06: kendaraan dalam jendela 30 hari dan yang terlambat + toggle notifikasi.
class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    return ValueListenableBuilder<int>(
      valueListenable: s.changes,
      builder: (context, _, _) {
        final today = dateOnly(DateTime.now());
        final all = s.vehicles.getAll();
        final due = all.where((v) => dueStatus(dueDate: v.dueDate, today: today) != DueStatus.aman).toList();
        final nearest = all.where((v) => !due.contains(v)).firstOrNull;
        return Scaffold(
          appBar: AppBar(title: const Text('Pengingat')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (due.isEmpty)
                SizedBox(
                  height: 220,
                  child: EmptyState(
                    title: 'Belum ada yang perlu dibayar',
                    message: nearest == null
                        ? 'Tidak ada jatuh tempo dalam 30 hari ke depan.'
                        : 'Tidak ada jatuh tempo dalam 30 hari ke depan. Paling dekat: '
                              '${nearest.plateNumber}, ${shortDate(nearest.dueDate)}.',
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final (i, v) in due.indexed) ...[if (i > 0) const Divider(), _DueRow(v: v, today: today)],
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'Kendaraan muncul di sini mulai 30 hari sebelum jatuh tempo.',
                style: TextStyle(fontSize: 12, color: AppColors.ink3),
              ),
              const SizedBox(height: 16),
              const _NotificationCard(),
            ],
          ),
        );
      },
    );
  }
}

class _DueRow extends StatelessWidget {
  const _DueRow({required this.v, required this.today});
  final Vehicle v;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final days = daysBetween(today, v.dueDate);
    final late = days < 0;
    final b = breakdownFor(v, today);
    final fg = late || days == 0 ? AppColors.late : AppColors.due;
    final bg = late || days == 0 ? AppColors.lateBg : AppColors.dueBg;
    final text = late
        ? 'Lewat jatuh tempo ${shortDate(v.dueDate)}. Total sekarang ${rupiah(b.total)}, denda bertambah tiap bulan.'
        : 'Jatuh tempo ${dayDate(v.dueDate)}. Siapkan ${rupiah(b.total)}.';
    return InkWell(
      onTap: () => VehicleListScreen.openDetail(context, v),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
              child: Column(
                children: [
                  Text(
                    '${days.abs()}',
                    style: TextStyle(
                      fontFamily: kCondensed,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: fg,
                      height: 1,
                    ),
                  ),
                  Text(late ? 'hari lewat' : 'hari lagi', style: TextStyle(fontSize: 11, color: fg)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Plate(v.plateNumber),
                  const SizedBox(height: 6),
                  Text(text, style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatefulWidget {
  const _NotificationCard();

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool _denied = false;
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    setState(() => _busy = true);
    final r = await setNotifications(on);
    if (!mounted) return;
    if (r == ToggleResult.on) permissionRevoked = false;
    setState(() {
      _busy = false;
      _denied = r == ToggleResult.denied;
    });
    if (r == ToggleResult.denied) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(deniedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = AppServices.instance.settings.notificationsOn;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notifikasi di HP', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      SizedBox(height: 2),
                      Text(
                        'Sekitar jam 08.00 pada H-30, H-7, H-1, dan hari H.',
                        style: TextStyle(fontSize: 13, color: AppColors.ink2),
                      ),
                    ],
                  ),
                ),
                Switch(key: const Key('toggleNotif'), value: on, onChanged: _busy ? null : _toggle),
              ],
            ),
            if ((_denied || permissionRevoked) && !on) ...[
              const SizedBox(height: 8),
              Text(
                '${permissionRevoked && !_denied ? 'Izin notifikasi dicabut di Setelan, jadi toggle dimatikan.' : 'Izin notifikasi ditolak.'} '
                'Pengingat tetap muncul sebagai banner. Untuk notifikasi, buka Setelan HP, '
                'pilih Aplikasi, lalu Pengingat Pajak, lalu Notifikasi, nyalakan, lalu nyalakan toggle ini lagi.',
                style: TextStyle(fontSize: 12, color: AppColors.late),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
