// Utilitas tanggal pure Dart. Semua tanggal dibandingkan tanpa jam.

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Tambah [months] bulan. Kalau tanggalnya tidak ada di bulan tujuan
/// (mis. 31 Jan + 1 bulan), dijepit ke hari terakhir bulan itu (28/29 Feb).
DateTime addMonths(DateTime d, int months) {
  final totalMonths = d.year * 12 + (d.month - 1) + months;
  final year = totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  final day = d.day > lastDay ? lastDay : d.day;
  return DateTime(year, month, day);
}

/// Selisih hari kalender (b - a), aman dari pergeseran jam musim panas.
int daysBetween(DateTime a, DateTime b) {
  final ua = DateTime.utc(a.year, a.month, a.day);
  final ub = DateTime.utc(b.year, b.month, b.day);
  return ub.difference(ua).inDays;
}
