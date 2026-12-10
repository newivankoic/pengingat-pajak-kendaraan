import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pengingat_pajak_kendaraan/format.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('Format rupiah tanpa desimal', () {
    expect(rupiah(3323000), 'Rp3.323.000');
    expect(rupiah(335000), 'Rp335.000');
  });

  test('Nomor polisi dirapikan', () {
    expect(normalizePlate(' b4721kjt '), 'B 4721 KJT');
    expect(normalizePlate('d  1834   afr'), 'D 1834 AFR');
    expect(normalizePlate('ab-5512-xm'), 'AB 5512 XM');
  });

  test('Pola nomor polisi', () {
    expect(plateRegExp.hasMatch('B 4721 KJT'), isTrue);
    expect(plateRegExp.hasMatch('B 1'), isTrue);
    expect(plateRegExp.hasMatch('ABC 1234 X'), isFalse);
    expect(plateRegExp.hasMatch('B 12345 X'), isFalse);
  });

  test('Tanggal Indonesia', () {
    expect(shortDate(DateTime(2026, 12, 15)), '15 Des 2026');
  });

  test('Nominal untuk screen reader', () {
    expect(rupiahSpoken(335000), '335 ribu rupiah');
    expect(rupiahSpoken(20000000), '20 juta rupiah');
  });
}
