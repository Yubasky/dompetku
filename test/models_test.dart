import 'package:flutter_test/flutter_test.dart';

import 'package:dompetku/models/category.dart';
import 'package:dompetku/models/monthly_summary.dart';
import 'package:dompetku/models/profile.dart';
import 'package:dompetku/models/transaction_model.dart';
import 'package:dompetku/models/wallet.dart';

void main() {
  group('Wallet', () {
    test('parsing saldo dari int, double, dan string', () {
      expect(Wallet.fromJson({'saldo': 1000}).balance, 1000);
      expect(Wallet.fromJson({'saldo': 12.5}).balance, 12.5);
      expect(Wallet.fromJson({'saldo': '2500.00'}).balance, 2500);
    });

    test('aman terhadap null', () {
      final w = Wallet.fromJson({});
      expect(w.id, '');
      expect(w.name, '');
      expect(w.balance, 0);
      expect(w.iconName, 'wallet');
    });

    test('toJson dan copyWith', () {
      final w = Wallet.fromJson({
        'id': '1',
        'pengguna_id': 'u',
        'nama': 'Tunai',
        'saldo': 10,
        'nama_ikon': 'money',
      });
      expect(w.toJson()['nama'], 'Tunai');
      expect(w.copyWith(name: 'Bank').name, 'Bank');
      expect(w.copyWith(name: 'Bank').balance, 10);
    });
  });

  group('Category', () {
    test('kategori sistem jika pengguna_id null', () {
      final c = Category.fromJson({
        'id': 'c1',
        'pengguna_id': null,
        'nama': 'Gaji',
        'tipe': 'pemasukan',
        'nama_ikon': 'payments',
        'kode_warna': '#10B981',
      });
      expect(c.isSystem, isTrue);
      expect(c.isIncome, isTrue);
      expect(c.toJson()['kode_warna'], '#10B981');
    });

    test('kategori milik pengguna', () {
      final c = Category.fromJson({'pengguna_id': 'u1', 'tipe': 'pengeluaran'});
      expect(c.isSystem, isFalse);
      expect(c.isIncome, isFalse);
    });
  });

  group('TransactionModel', () {
    test('parsing dengan join kategori dan dompet', () {
      final t = TransactionModel.fromJson({
        'id': 't1',
        'pengguna_id': 'u',
        'dompet_id': 'w1',
        'kategori_id': 'c1',
        'tipe': 'pengeluaran',
        'jumlah': '15000.00',
        'catatan': 'Makan siang',
        'tanggal_transaksi': '2026-12-01',
        'kategori': {
          'nama': 'Makan & Minum',
          'nama_ikon': 'restaurant',
          'kode_warna': '#EF4444',
        },
        'dompet': {'nama': 'Tunai'},
      });
      expect(t.amount, 15000);
      expect(t.isIncome, isFalse);
      expect(t.date, DateTime(2026, 12, 1));
      expect(t.categoryName, 'Makan & Minum');
      expect(t.walletName, 'Tunai');
      expect(t.toJson()['tanggal_transaksi'], '2026-12-01');
    });

    test('aman jika join tidak ada', () {
      final t = TransactionModel.fromJson({'jumlah': 5});
      expect(t.categoryName, 'Tanpa kategori');
      expect(t.walletName, '');
      expect(t.note, '');
    });
  });

  group('Profile', () {
    test('parsing dan nama depan', () {
      final p = Profile.fromJson({
        'id': 'u',
        'nama_lengkap': 'Budi Santoso',
        'anggaran_bulanan': '3000000',
      });
      expect(p.monthlyBudget, 3000000);
      expect(p.firstName, 'Budi');
    });

    test('nama kosong memakai Pengguna', () {
      expect(Profile.fromJson({}).firstName, 'Pengguna');
    });
  });

  group('MonthlySummary', () {
    test('parsing RPC dan urutan kategori pengeluaran', () {
      final s = MonthlySummary.fromJson({
        'total_pemasukan': 5000000,
        'total_pengeluaran': '300000.00',
        'per_kategori': [
          {'nama_kategori': 'A', 'tipe': 'pengeluaran', 'total': 100000},
          {'nama_kategori': 'B', 'tipe': 'pengeluaran', 'total': 200000},
          {'nama_kategori': 'Gaji', 'tipe': 'pemasukan', 'total': 5000000},
        ],
      });
      expect(s.totalIncome, 5000000);
      expect(s.totalExpense, 300000);
      expect(s.net, 4700000);
      expect(s.expenseCategories.map((c) => c.name), ['B', 'A']);
    });

    test('kosong jika per_kategori tidak valid', () {
      final s = MonthlySummary.fromJson({'per_kategori': null});
      expect(s.perCategory, isEmpty);
      expect(s.totalExpense, 0);
    });

    test('DailyFlow', () {
      final d = DailyFlow.fromJson({'hari': 3, 'pemasukan': 1, 'pengeluaran': 2});
      expect(d.day, 3);
      expect(d.expense, 2);
    });
  });
}

