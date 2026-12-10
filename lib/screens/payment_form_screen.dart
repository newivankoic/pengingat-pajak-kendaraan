import 'package:material_ui/material_ui.dart';

import '../data/app_services.dart';
import '../format.dart';
import '../models/vehicle.dart';
import '../services/date_utils.dart';
import '../services/tax_calculator.dart';
import '../theme.dart';
import '../widgets/plate.dart';
import '../widgets/tax_breakdown_card.dart';

/// Layar 04: bottom sheet catat pembayaran.
Future<void> showPaymentSheet(BuildContext context, Vehicle v) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: AppColors.surface,
  builder: (_) => PaymentSheet(vehicle: v),
);

class PaymentSheet extends StatefulWidget {
  const PaymentSheet({super.key, required this.vehicle});
  final Vehicle vehicle;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  DateTime _paidAt = dateOnly(DateTime.now());
  bool _saving = false;

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(today.year - 5),
      lastDate: today, // tidak boleh setelah hari ini
      helpText: 'Tanggal bayar',
    );
    if (d != null) setState(() => _paidAt = dateOnly(d));
  }

  Future<void> _save() async {
    if (_paidAt.isAfter(dateOnly(DateTime.now()))) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final Vehicle updated;
    try {
      (_, updated) = await AppServices.instance.recordPayment(widget.vehicle, _paidAt);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menyimpan pembayaran. Coba lagi.')));
      return;
    }
    nav.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Pembayaran ${updated.plateNumber} tersimpan. '
          'Jatuh tempo berikutnya ${shortDate(updated.dueDate)}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vehicle;
    final b = breakdownFor(v, _paidAt);
    final next = nextDueDate(v.dueDate, anchorDay: v.dueDay);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Catat pembayaran',
                      style: TextStyle(fontFamily: kCondensed, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Plate(v.plateNumber),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Tanggal bayar',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              InkWell(
                key: const Key('fieldTanggalBayar'),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_month_outlined)),
                  child: Text(shortDate(_paidAt), style: const TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Denda dihitung ulang dari tanggal ini.',
                style: TextStyle(fontSize: 12, color: AppColors.ink3),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TaxBreakdownCard(b: b, title: '', boxed: false),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.act.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_available_outlined, color: AppColors.act, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Jatuh tempo berikutnya jadi '),
                            TextSpan(
                              text: shortDate(next),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('btnSimpanBayar'),
                onPressed: _saving ? null : _save,
                child: const Text('Simpan pembayaran'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
