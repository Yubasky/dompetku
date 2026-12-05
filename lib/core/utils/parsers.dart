import 'package:intl/intl.dart';

/// Parsing aman angka dari JSON (bisa int, double, String, atau null)
double parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

/// Parsing aman tanggal (hanya bagian tanggal)
DateTime parseDate(dynamic value) {
  if (value is DateTime) return DateTime(value.year, value.month, value.day);
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      final local = parsed.isUtc ? parsed.toLocal() : parsed;
      return DateTime(local.year, local.month, local.day);
    }
  }
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Format tanggal untuk dikirim ke database (yyyy-MM-dd)
String formatDbDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

