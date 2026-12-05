import 'package:intl/intl.dart';

/// Format angka ke Rupiah tanpa desimal: Rp 1.250.000
String formatRupiah(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

/// Format ringkas untuk sumbu grafik: 1,5jt / 250rb
String formatCompact(double value) {
  final abs = value.abs();
  if (abs >= 1000000) {
    final v = value / 1000000;
    return '${_trim(v)}jt';
  }
  if (abs >= 1000) {
    final v = value / 1000;
    return '${_trim(v)}rb';
  }
  return value.toStringAsFixed(0);
}

String _trim(double v) {
  final text = v.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// Format tanggal lengkap: Senin, 1 Desember 2026
String formatTanggalLengkap(DateTime date) {
  return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
}

/// Format tanggal pendek: 1 Des 2026
String formatTanggalPendek(DateTime date) {
  return DateFormat('d MMM yyyy', 'id_ID').format(date);
}

/// Format bulan dan tahun: Desember 2026
String formatBulanTahun(DateTime date) {
  return DateFormat('MMMM yyyy', 'id_ID').format(date);
}

/// Nama bulan singkat: Des
String formatBulanSingkat(int month) {
  return DateFormat('MMM', 'id_ID').format(DateTime(2000, month));
}
