import 'package:intl/intl.dart';

String get _activeLocale => Intl.defaultLocale ?? 'id_ID';

/// Format angka ke Rupiah tanpa desimal: Rp 1.250.000
String formatRupiah(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

/// Format ringkas untuk sumbu grafik: 1,5jt / 250rb (atau 1.5M / 250K)
String formatCompact(double value) {
  final isEn = _activeLocale.startsWith('en');
  final abs = value.abs();
  if (abs >= 1000000) {
    final v = value / 1000000;
    return '${_trim(v)}${isEn ? 'M' : 'jt'}';
  }
  if (abs >= 1000) {
    final v = value / 1000;
    return '${_trim(v)}${isEn ? 'K' : 'rb'}';
  }
  return value.toStringAsFixed(0);
}

String _trim(double v) {
  final text = v.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// Format tanggal lengkap sesuai bahasa aktif
String formatTanggalLengkap(DateTime date) {
  return DateFormat('EEEE, d MMMM yyyy', _activeLocale).format(date);
}

/// Format tanggal pendek sesuai bahasa aktif
String formatTanggalPendek(DateTime date) {
  return DateFormat('d MMM yyyy', _activeLocale).format(date);
}

/// Format bulan dan tahun sesuai bahasa aktif
String formatBulanTahun(DateTime date) {
  return DateFormat('MMMM yyyy', _activeLocale).format(date);
}

/// Nama bulan singkat sesuai bahasa aktif
String formatBulanSingkat(int month) {
  return DateFormat('MMM', _activeLocale).format(DateTime(2000, month));
}
