/// Jenis kendaraan. Menentukan tarif SWDKLLJ.
enum VehicleType { motor, mobil }

/// Data kendaraan milik pengguna.
class Vehicle {
  final String id;
  final String plateNumber; // contoh: "B 1234 XYZ", disimpan huruf besar
  final VehicleType type;
  final int njkb; // rupiah, > 0
  final int ownershipOrder; // 1 = pertama, 2 = kedua, 3+ = ketiga dst.
  final DateTime dueDate; // tanggal saja (jam 00:00), jatuh tempo berikutnya
  final String? stnkPhotoRef; // path relatif di folder dokumen app, mis. 'stnk/<id>_<ts>.jpg'
  final int notificationId; // id notifikasi Android, stabil antar-run
  /// Tanggal jatuh tempo asli (1-31) yang dipilih pengguna. Dipakai saat jatuh tempo
  /// maju 1 tahun supaya 29 Feb yang sempat jadi 28 Feb kembali ke 29 Feb di tahun kabisat.
  final int dueDay;
  final DateTime createdAt;

  Vehicle({
    required this.id,
    required this.plateNumber,
    required this.type,
    required this.njkb,
    required this.ownershipOrder,
    required this.dueDate,
    this.stnkPhotoRef,
    required this.notificationId,
    required this.createdAt,
    int? dueDay,
  }) : dueDay = dueDay ?? dueDate.day;

  Vehicle copyWith({DateTime? dueDate, String? stnkPhotoRef}) => Vehicle(
    id: id,
    plateNumber: plateNumber,
    type: type,
    njkb: njkb,
    ownershipOrder: ownershipOrder,
    dueDate: dueDate ?? this.dueDate,
    stnkPhotoRef: stnkPhotoRef ?? this.stnkPhotoRef,
    notificationId: notificationId,
    createdAt: createdAt,
    dueDay: dueDay,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'plateNumber': plateNumber,
    'type': type.name,
    'njkb': njkb,
    'ownershipOrder': ownershipOrder,
    'dueDate': _ymd(dueDate),
    'stnkPhotoRef': stnkPhotoRef,
    'notificationId': notificationId,
    'createdAt': createdAt.toIso8601String(),
    'dueDay': dueDay,
  };

  factory Vehicle.fromMap(Map<String, dynamic> m) => Vehicle(
    id: m['id'] as String,
    plateNumber: m['plateNumber'] as String,
    type: VehicleType.values.byName(m['type'] as String),
    njkb: m['njkb'] as int,
    ownershipOrder: m['ownershipOrder'] as int,
    dueDate: DateTime.parse(m['dueDate'] as String),
    stnkPhotoRef: m['stnkPhotoRef'] as String?,
    notificationId: m['notificationId'] as int,
    createdAt: DateTime.parse(m['createdAt'] as String),
    dueDay: m['dueDay'] as int?, // data lama tanpa field ini memakai hari dari dueDate
  );
}

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
