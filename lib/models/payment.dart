/// Satu catatan pembayaran. Nominal disimpan sebagai snapshot saat bayar,
/// jadi riwayat tidak berubah walaupun data kendaraan diedit kemudian.
class Payment {
  final String id;
  final String vehicleId;
  final DateTime paidAt; // tanggal bayar
  final DateTime dueDateCovered; // jatuh tempo yang dilunasi
  final int pkb;
  final int swdkllj;
  final int lateMonths;
  final int fine;
  final int total;

  const Payment({
    required this.id,
    required this.vehicleId,
    required this.paidAt,
    required this.dueDateCovered,
    required this.pkb,
    required this.swdkllj,
    required this.lateMonths,
    required this.fine,
    required this.total,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'vehicleId': vehicleId,
    'paidAt': paidAt.toIso8601String(),
    'dueDateCovered': dueDateCovered.toIso8601String(),
    'pkb': pkb,
    'swdkllj': swdkllj,
    'lateMonths': lateMonths,
    'fine': fine,
    'total': total,
  };

  factory Payment.fromMap(Map<String, dynamic> m) => Payment(
    id: m['id'] as String,
    vehicleId: m['vehicleId'] as String,
    paidAt: DateTime.parse(m['paidAt'] as String),
    dueDateCovered: DateTime.parse(m['dueDateCovered'] as String),
    pkb: m['pkb'] as int,
    swdkllj: m['swdkllj'] as int,
    lateMonths: m['lateMonths'] as int,
    fine: m['fine'] as int,
    total: m['total'] as int,
  );
}
