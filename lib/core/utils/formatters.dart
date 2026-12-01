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

/// Format tanggal ke format Indonesia: Senin, 1 Desember 2026
String formatTanggalLengkap(DateTime date) {
  final formatter = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  return formatter.format(date);
}

/// Format tanggal pendek: 1 Des 2026
String formatTanggalPendek(DateTime date) {
  final formatter = DateFormat('d MMM yyyy', 'id_ID');
  return formatter.format(date);
}
