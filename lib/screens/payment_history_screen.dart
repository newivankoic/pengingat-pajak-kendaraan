import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../format.dart';
import '../models/payment.dart';
import '../services/date_utils.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/plate.dart';

/// Layar 05: riwayat pembayaran, filter per plat, dikelompokkan per tahun.
class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  String? _vehicleId; // null = semua

  @override
  Widget build(BuildContext context) {
    final s = AppServices.instance;
    return ValueListenableBuilder<int>(
      valueListenable: s.changes,
      builder: (context, _, _) {
        final vehicles = s.vehicles.getAll();
        final plates = {for (final v in vehicles) v.id: v.plateNumber};
        if (_vehicleId != null && !plates.containsKey(_vehicleId)) _vehicleId = null;
        final all = s.payments.getAll().where((p) => _vehicleId == null || p.vehicleId == _vehicleId).toList();
        final byYear = <int, List<Payment>>{};
        for (final p in all) {
          byYear.putIfAbsent(p.paidAt.year, () => []).add(p);
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Riwayat')),
          body: Column(
            children: [
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip('Semua', _vehicleId == null, () => setState(() => _vehicleId = null)),
                    for (final e in plates.entries)
                      _chip(e.value, _vehicleId == e.key, () => setState(() => _vehicleId = e.key)),
                  ],
                ),
              ),
              Expanded(
                child: all.isEmpty
                    ? const EmptyState(title: 'Riwayat kosong', message: 'Belum ada pembayaran dicatat.')
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          for (final year in byYear.keys) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 8),
                              child: Text(
                                '$year',
                                style: const TextStyle(
                                  fontFamily: kCondensed,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Card(
                              child: Column(
                                children: [
                                  for (final (i, p) in byYear[year]!.indexed) ...[
                                    if (i > 0) const Divider(),
                                    _row(p, plates[p.vehicleId] ?? '-'),
                                  ],
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text('Total dibayar $year', style: const TextStyle(color: AppColors.ink2)),
                                  ),
                                  Text(
                                    rupiah(byYear[year]!.fold(0, (a, p) => a + p.total)),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: kTabular),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.ink,
      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.ink, fontWeight: FontWeight.w600),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
    ),
  );

  Widget _row(Payment p, String plate) {
    final lateDays = daysBetween(p.dueDateCovered, p.paidAt);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Plate(plate),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shortDate(p.paidAt), style: const TextStyle(fontSize: 14)),
                Text(
                  lateDays > 0 ? 'Telat $lateDays hari' : 'Tepat waktu',
                  style: TextStyle(fontSize: 12, color: lateDays > 0 ? AppColors.late : AppColors.ink3),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rupiah(p.total),
                style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: kTabular),
              ),
              Text(
                p.fine > 0 ? 'denda ${rupiah(p.fine)}' : 'tanpa denda',
                style: TextStyle(fontSize: 12, color: p.fine > 0 ? AppColors.late : AppColors.ink3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
