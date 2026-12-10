import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../models/vehicle.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';
import 'due_status_badge.dart';
import 'plate.dart';

/// Kartu kendaraan di Daftar: garis tepi kiri berwarna status.
class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle, required this.today, this.onTap, this.onLongPress});
  final Vehicle vehicle;
  final DateTime today;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final v = vehicle;
    final st = DueStyle.of(v.dueDate, today);
    final b = breakdownFor(v, today);
    return Card(
      key: Key('card_${v.plateNumber}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: st.bar, width: 4)),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Plate(v.plateNumber, size: PlateSize.medium),
                  DueStatusBadge(style: st),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    v.type == VehicleType.motor ? Icons.two_wheeler_outlined : Icons.directions_car_outlined,
                    size: 18,
                    color: AppColors.ink3,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${typeLabel(v.type)} · kepemilikan ke-${v.ownershipOrder} · jatuh tempo ${shortDate(v.dueDate)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.ink2),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      b.isLate ? 'Total + denda ${b.lateMonths} bulan' : 'Total bayar',
                      style: const TextStyle(fontSize: 12, color: AppColors.ink3),
                    ),
                  ),
                  Semantics(
                    label: rupiahSpoken(b.total),
                    excludeSemantics: true,
                    child: Text(
                      rupiah(b.total),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFeatures: kTabular,
                        color: b.isLate ? AppColors.late : AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
