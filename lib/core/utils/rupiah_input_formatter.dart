import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// TextInputFormatter yang memformat angka menjadi pemisah ribuan Indonesia
/// Contoh: 1250000 -> 1.250.000
class RupiahInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,###', 'id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Hapus semua karakter non-digit
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final number = int.tryParse(digitsOnly);
    if (number == null) return oldValue;

    final formatted = _formatter.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Konversi string terformat Rupiah menjadi double
double parseRupiahToDouble(String formatted) {
  final cleaned = formatted.replaceAll(RegExp(r'[^0-9]'), '');
  return double.tryParse(cleaned) ?? 0;
}
