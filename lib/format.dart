import 'package:intl/intl.dart';

import 'models/vehicle.dart';

final _rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
final _thousands = NumberFormat.decimalPattern('id_ID');

String rupiah(int v) => _rupiah.format(v);
String thousands(int v) => _thousands.format(v);
String shortDate(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);
String longDate(DateTime d) => DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(d);
String dayDate(DateTime d) => DateFormat('EEEE d MMM', 'id_ID').format(d);

String typeLabel(VehicleType t) => t == VehicleType.motor ? 'Motor' : 'Mobil';

/// Untuk screen reader: 335000 -> "335 ribu rupiah".
String rupiahSpoken(int v) {
  if (v >= 1000000 && v % 1000000 == 0) return '${v ~/ 1000000} juta rupiah';
  if (v >= 1000 && v % 1000 == 0) return '${thousands(v ~/ 1000)} ribu rupiah';
  return '${thousands(v)} rupiah';
}

/// Rapikan nomor polisi: huruf besar, spasi tunggal, pisah huruf/angka.
String normalizePlate(String raw) {
  var s = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9 ]'), ' ');
  s = s.replaceAllMapped(RegExp(r'([A-Z])(\d)'), (m) => '${m[1]} ${m[2]}');
  s = s.replaceAllMapped(RegExp(r'(\d)([A-Z])'), (m) => '${m[1]} ${m[2]}');
  return s.trim().replaceAll(RegExp(r'\s+'), ' ');
}

final plateRegExp = RegExp(r'^[A-Z]{1,2} \d{1,4}( [A-Z]{1,3})?$');
