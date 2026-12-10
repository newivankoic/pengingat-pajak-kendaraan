import 'package:material_ui/material_ui.dart';

import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';

/// Warna dan teks status jatuh tempo. Status selalu disertai teks.
class DueStyle {
  const DueStyle(this.fg, this.bg, this.bar, this.label);
  final Color fg, bg, bar;
  final String label;

  factory DueStyle.of(DateTime dueDate, DateTime today) {
    final days = daysBetween(today, dueDate);
    switch (dueStatus(dueDate: dueDate, today: today)) {
      case DueStatus.terlambat:
        return DueStyle(AppColors.late, AppColors.lateBg, AppColors.late, 'Terlambat ${-days} hari');
      case DueStatus.hariIni:
        return const DueStyle(AppColors.late, AppColors.lateBg, AppColors.late, 'Hari ini');
      case DueStatus.segera:
        return DueStyle(AppColors.due, AppColors.dueBg, AppColors.dueBar, '$days hari lagi');
      case DueStatus.aman:
        return const DueStyle(AppColors.ok, AppColors.okBg, AppColors.ok, 'Aman');
    }
  }
}

class DueStatusBadge extends StatelessWidget {
  const DueStatusBadge({super.key, required this.style});
  final DueStyle style;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(6)),
    child: Text(
      style.label,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: style.fg),
    ),
  );
}
