import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../format.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';
import '../widgets/plate.dart';
import '../widgets/stnk_photo_card.dart';
import '../widgets/tax_breakdown_card.dart';
import 'payment_form_screen.dart';
import 'vehicle_form_screen.dart';
import 'vehicle_list_screen.dart' show confirmDelete;

/// Layar 02: rincian PKB, SWDKLLJ, denda, total, foto STNK, pembayaran terakhir.
class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key, required this.vehicleId});
  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    return ValueListenableBuilder<int>(
      valueListenable: s.changes,
      builder: (context, _, _) {
        final v = s.vehicles.getById(vehicleId);
        if (v == null) return const Scaffold(body: SizedBox.shrink());
        final today = dateOnly(DateTime.now());
        final b = breakdownFor(v, today);
        final last = s.payments.paymentsFor(v.id).firstOrNull;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail kendaraan', style: TextStyle(fontSize: 20)),
            centerTitle: true,
            actions: [
              IconButton(
                key: const Key('btnUbah'),
                tooltip: 'Ubah',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => VehicleFormScreen(edit: v))),
              ),
              IconButton(
                key: const Key('btnHapus'),
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await confirmDelete(context, v) && context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Center(child: Plate(v.plateNumber, size: PlateSize.large)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${typeLabel(v.type)} · kepemilikan ke-${v.ownershipOrder}',
                  style: const TextStyle(color: AppColors.ink2),
                ),
              ),
              const SizedBox(height: 16),
              _StatusAlert(v: v, today: today, lateMonths: b.lateMonths),
              TaxBreakdownCard(b: b),
              const SizedBox(height: 12),
              StnkPhotoCard(vehicle: v),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pembayaran terakhir',
                        style: TextStyle(fontFamily: kCondensed, fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (last == null)
                        const Text('Belum ada pembayaran dicatat.', style: TextStyle(color: AppColors.ink3))
                      else
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${shortDate(last.paidAt)} · ${last.lateMonths == 0 ? 'tepat waktu' : 'telat ${last.lateMonths} bulan'}',
                                style: const TextStyle(color: AppColors.ink2),
                              ),
                            ),
                            Text(
                              rupiah(last.total),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: kTabular),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                key: const Key('btnCatatBayar'),
                onPressed: () => showPaymentSheet(context, v),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Catat pembayaran'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusAlert extends StatelessWidget {
  const _StatusAlert({required this.v, required this.today, required this.lateMonths});
  final Vehicle v;
  final DateTime today;
  final int lateMonths;

  @override
  Widget build(BuildContext context) {
    final days = daysBetween(today, v.dueDate);
    final st = dueStatus(dueDate: v.dueDate, today: today);
    if (st == DueStatus.aman) return const SizedBox.shrink();
    final late = st == DueStatus.terlambat;
    final title = late
        ? 'Lewat jatuh tempo ${-days} hari'
        : st == DueStatus.hariIni
        ? 'Jatuh tempo hari ini'
        : 'Jatuh tempo $days hari lagi, ${dayDate(v.dueDate)}';
    final body = late
        ? 'Jatuh tempo ${shortDate(v.dueDate)}. Sisa hari dihitung satu bulan penuh, jadi denda $lateMonths bulan.'
        : 'Bayar sebelum ${shortDate(v.dueDate)} supaya tidak kena denda.';
    final fg = late || st == DueStatus.hariIni ? AppColors.late : AppColors.due;
    final bg = late || st == DueStatus.hariIni ? AppColors.lateBg : AppColors.dueBg;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: fg, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w700, color: fg),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: TextStyle(fontSize: 13, color: fg)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
