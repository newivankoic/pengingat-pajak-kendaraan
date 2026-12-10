import 'package:material_ui/material_ui.dart';

import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';

/// Banner di layar Daftar untuk kendaraan terlambat atau jatuh tempo <= 30 hari.
/// Cadangan bila notifikasi ditolak. Dihitung ulang setiap layar dibangun.
class DueBanner extends StatelessWidget {
  const DueBanner({super.key, required this.vehicles, required this.today, required this.onTap});
  final List<Vehicle> vehicles;
  final DateTime today;
  final VoidCallback onTap;

  static List<Vehicle> needing(List<Vehicle> all, DateTime today) =>
      all.where((v) => dueStatus(dueDate: v.dueDate, today: today) != DueStatus.aman).toList();

  @override
  Widget build(BuildContext context) {
    final list = needing(vehicles, today);
    if (list.isEmpty) return const SizedBox.shrink();
    final parts = list
        .map((v) {
          final d = daysBetween(today, v.dueDate);
          if (d < 0) return '${v.plateNumber} terlambat';
          if (d == 0) return '${v.plateNumber} hari ini';
          return '${v.plateNumber} $d hari lagi';
        })
        .join(' · ');
    return Material(
      color: AppColors.dueBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.dueBar),
      ),
      child: InkWell(
        key: const Key('dueBanner'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.notifications_active_outlined, color: AppColors.due),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${list.length} kendaraan perlu dibayar',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(parts, style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
                  ],
                ),
              ),
              const Text(
                'Lihat',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.act),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
