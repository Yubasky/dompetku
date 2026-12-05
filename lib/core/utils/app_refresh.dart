import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';

/// Memuat ulang semua data terkait (saldo, ringkasan, riwayat, statistik).
/// Buat instance-nya SEBELUM `await` agar tidak memakai BuildContext
/// melintasi async gap.
class DataRefresher {
  final WalletProvider _wallets;
  final TransactionProvider _transactions;
  final StatisticsProvider _stats;

  DataRefresher._(this._wallets, this._transactions, this._stats);

  factory DataRefresher.of(BuildContext context) => DataRefresher._(
        context.read<WalletProvider>(),
        context.read<TransactionProvider>(),
        context.read<StatisticsProvider>(),
      );

  Future<void> refreshAll() => Future.wait<void>([
        _wallets.load(),
        _transactions.loadHome(),
        _transactions.loadHistory(),
        _stats.load(),
      ]);
}

/// Muat ulang semua data terkait setelah ada perubahan transaksi/dompet.
Future<void> refreshAllData(BuildContext context) =>
    DataRefresher.of(context).refreshAll();

/// Muat data awal setelah login
void loadInitialData(BuildContext context, {String fallbackName = ''}) {
  final categories = context.read<CategoryProvider>();
  final profile = context.read<ProfileProvider>();
  unawaited(categories.load());
  unawaited(profile.load(fallbackName: fallbackName));
  unawaited(refreshAllData(context));
}
