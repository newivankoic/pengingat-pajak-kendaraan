import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../format.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';
import '../widgets/due_banner.dart';
import '../widgets/empty_state.dart';
import '../widgets/vehicle_card.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_form_screen.dart';

/// Layar 01 Daftar (dan 07 Kosong).
class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key, required this.onOpenReminders});
  final VoidCallback onOpenReminders;

  static Future<void> openForm(BuildContext context, {Vehicle? edit}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => VehicleFormScreen(edit: edit)));

  static void openDetail(BuildContext context, Vehicle v) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => VehicleDetailScreen(vehicleId: v.id)));

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    return ValueListenableBuilder<int>(
      valueListenable: s.changes,
      builder: (context, _, _) {
        final today = dateOnly(DateTime.now());
        final list = s.vehicles.getAll();
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 72,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kendaraan'),
                Text(
                  longDate(today),
                  style: const TextStyle(
                    fontFamily: 'Barlow',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.ink3,
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fabTambah'),
            onPressed: () => openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('Tambah kendaraan', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          body: list.isEmpty
              ? const EmptyState(
                  showPlate: true,
                  title: 'Belum ada kendaraan',
                  message:
                      'Masukkan nomor polisi, NJKB, dan tanggal jatuh tempo dari STNK. '
                      'Pajaknya langsung dihitung dan kamu diingatkan 30 hari sebelumnya.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  children: [
                    DueBanner(
                      vehicles: list,
                      today: today,
                      onTap: () {
                        final need = DueBanner.needing(list, today);
                        need.length == 1 ? openDetail(context, need.first) : onOpenReminders();
                      },
                    ),
                    const SizedBox(height: 12),
                    _StatusStrip(list: list, today: today),
                    const SizedBox(height: 12),
                    for (final v in list) ...[
                      VehicleCard(
                        vehicle: v,
                        today: today,
                        onTap: () => openDetail(context, v),
                        onLongPress: () => _showActions(context, v),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        );
      },
    );
  }

  Future<void> _showActions(BuildContext context, Vehicle v) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text('Ubah ${v.plateNumber}'),
              onTap: () => Navigator.pop(c, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.late),
              title: const Text('Hapus', style: TextStyle(color: AppColors.late)),
              onTap: () => Navigator.pop(c, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'edit') {
      await openForm(context, edit: v);
    } else if (action == 'delete') {
      await confirmDelete(context, v);
    }
  }
}

/// Dialog konfirmasi hapus. Mengembalikan true bila terhapus.
Future<bool> confirmDelete(BuildContext context, Vehicle v) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('Hapus ${v.plateNumber}?'),
      content: const Text('Riwayat pembayaran, foto STNK, dan pengingat kendaraan ini ikut dihapus.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        TextButton(
          key: const Key('btnKonfirmasiHapus'),
          onPressed: () => Navigator.pop(c, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.late),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  await AppServices.instance.deleteVehicle(v);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${v.plateNumber} dihapus.')));
  }
  return true;
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.list, required this.today});
  final List<Vehicle> list;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    var late = 0, soon = 0, safe = 0;
    for (final v in list) {
      switch (dueStatus(dueDate: v.dueDate, today: today)) {
        case DueStatus.terlambat:
        case DueStatus.hariIni:
          late++;
        case DueStatus.segera:
          soon++;
        case DueStatus.aman:
          safe++;
      }
    }
    Widget cell(int n, String label, Color c) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$n',
              style: TextStyle(fontFamily: kCondensed, fontSize: 24, fontWeight: FontWeight.w700, color: c),
            ),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.ink3)),
          ],
        ),
      ),
    );
    return Card(
      child: IntrinsicHeight(
        child: Row(
          children: [
            cell(late, 'terlambat', AppColors.late),
            const VerticalDivider(width: 1),
            cell(soon, '≤ 30 hari', AppColors.due),
            const VerticalDivider(width: 1),
            cell(safe, 'aman', AppColors.ok),
          ],
        ),
      ),
    );
  }
}
