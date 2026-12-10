import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pengingat_pajak_kendaraan/models/vehicle.dart';
import 'package:pengingat_pajak_kendaraan/services/tax_calculator.dart';
import 'package:pengingat_pajak_kendaraan/widgets/tax_breakdown_card.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('Rincian bayar menampilkan rumus dan total (D 1834 AFR telat 68 hari)', (t) async {
    final v = Vehicle(
      id: 'v',
      plateNumber: 'D 1834 AFR',
      type: VehicleType.mobil,
      njkb: 150000000,
      ownershipOrder: 2,
      dueDate: DateTime(2026, 10, 3),
      notificationId: 1,
      createdAt: DateTime(2026),
    );
    final b = breakdownFor(v, DateTime(2026, 12, 10));
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TaxBreakdownCard(b: b)),
      ),
    );
    expect(find.text('Rp3.000.000'), findsOneWidget);
    expect(find.text('NJKB Rp150.000.000 × 2%'), findsOneWidget);
    expect(find.text('2% × PKB × 3 bulan'), findsOneWidget);
    expect(find.text('Rp180.000'), findsOneWidget);
    expect(find.text('Rp3.323.000'), findsOneWidget);
  });

  testWidgets('Tidak telat: baris denda disembunyikan', (t) async {
    final v = Vehicle(
      id: 'v',
      plateNumber: 'B 4721 KJT',
      type: VehicleType.motor,
      njkb: 20000000,
      ownershipOrder: 1,
      dueDate: DateTime(2026, 12, 15),
      notificationId: 1,
      createdAt: DateTime(2026),
    );
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TaxBreakdownCard(b: breakdownFor(v, DateTime(2026, 12, 10)))),
      ),
    );
    expect(find.text('Denda'), findsNothing);
    expect(find.text('Rp335.000'), findsOneWidget);
  });
}
