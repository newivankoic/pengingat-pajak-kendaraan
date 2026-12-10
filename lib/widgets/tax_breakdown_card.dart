import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';

/// Rincian PKB, SWDKLLJ, denda, dan total, dengan rumus di bawah tiap baris.
class TaxBreakdownCard extends StatelessWidget {
  const TaxBreakdownCard({super.key, required this.b, this.title = 'Rincian bayar', this.boxed = true});
  final TaxBreakdown b;
  final String title;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty) ...[
          Text(
            title,
            style: const TextStyle(fontFamily: kCondensed, fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
        ],
        _Row('PKB', b.pkb, 'NJKB ${rupiah(b.njkb)} × ${b.pkbRateLabel}'),
        _Row('SWDKLLJ', b.swdkllj, 'Tetap, tidak kena denda'),
        if (b.isLate)
          _Row('Denda', b.fine, '${b.finePercentPerMonth}% × PKB × ${b.lateMonths} bulan', color: AppColors.late),
        const Divider(height: 20, thickness: 2, color: AppColors.ink),
        _Row('Total', b.total, null, bold: true),
      ],
    );
    if (!boxed) return content;
    return Card(
      child: Padding(padding: const EdgeInsets.all(16), child: content),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, this.formula, {this.color, this.bold = false});
  final String label;
  final int value;
  final String? formula;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 18 : 15,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      color: color ?? AppColors.ink,
      fontFeatures: kTabular,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style),
                if (formula != null) Text(formula!, style: TextStyle(fontSize: 12, color: color ?? AppColors.ink3)),
              ],
            ),
          ),
          Semantics(
            label: rupiahSpoken(value),
            excludeSemantics: true,
            child: Text(rupiah(value), style: style),
          ),
        ],
      ),
    );
  }
}
