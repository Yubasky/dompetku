import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:dompetku/core/utils/formatters.dart';
import 'package:dompetku/core/utils/rupiah_input_formatter.dart';
import 'package:dompetku/core/utils/validators.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('formatRupiah', () {
    test('memakai pemisah ribuan titik tanpa desimal', () {
      final text = formatRupiah(1250000);
      expect(text, contains('1.250.000'));
      expect(text, contains('Rp'));
      expect(text, isNot(contains(',')));
    });

    test('nol', () {
      expect(formatRupiah(0), contains('0'));
    });
  });

  group('formatCompact', () {
    test('ribuan dan jutaan', () {
      expect(formatCompact(250000), '250rb');
      expect(formatCompact(1500000), '1.5jt');
      expect(formatCompact(2000000), '2jt');
      expect(formatCompact(500), '500');
    });
  });

  group('RupiahInputFormatter', () {
    final formatter = RupiahInputFormatter();

    TextEditingValue run(String text) => formatter.formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(text: text),
        );

    test('menambah pemisah ribuan', () {
      expect(run('1250000').text, '1.250.000');
      expect(run('1000').text, '1.000');
      expect(run('999').text, '999');
    });

    test('membuang karakter non-digit', () {
      expect(run('12ab50').text, '1.250');
      expect(run('abc').text, '');
    });

    test('parseRupiahToDouble mengembalikan angka bersih', () {
      expect(parseRupiahToDouble('1.250.000'), 1250000);
      expect(parseRupiahToDouble(''), 0);
    });
  });

  group('validators', () {
    test('email', () {
      expect(validateEmail('a@b.com'), isNull);
      expect(validateEmail('salah'), isNotNull);
      expect(validateEmail(''), isNotNull);
    });

    test('password minimal 8 karakter, huruf dan angka', () {
      expect(validatePassword('abc12345'), isNull);
      expect(validatePassword('abc123'), isNotNull);
      expect(validatePassword('abcdefgh'), isNotNull);
      expect(validatePassword('12345678'), isNotNull);
    });

    test('konfirmasi password', () {
      expect(validateConfirmPassword('abc12345', 'abc12345'), isNull);
      expect(validateConfirmPassword('x', 'abc12345'), isNotNull);
    });

    test('nominal harus lebih dari 0', () {
      expect(validateNominal('1.000'), isNull);
      expect(validateNominal('0'), isNotNull);
      expect(validateNominal(''), isNotNull);
    });
  });
}
