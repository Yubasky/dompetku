import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_refresh.dart';
import '../../providers/load_state.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/budget_progress.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/wallet_card.dart';

/// Dashboard: saldo, ringkasan bulan ini, anggaran, dompet, transaksi terbaru
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallets = context.watch<WalletProvider>();
    final tx = context.watch<TransactionProvider>();
    final profile = context.watch<ProfileProvider>();

    final firstLoad = (tx.homeState == LoadState.idle ||
            tx.homeState == LoadState.loading) &&
        tx.recent.isEmpty &&
        wallets.wallets.isEmpty;
    final failed = tx.homeState == LoadState.error &&
        tx.recent.isEmpty &&
        wallets.wallets.isEmpty;

    Widget body;
    if (firstLoad) {
      body = const LoadingView();
    } else if (failed) {
      body = ErrorView(
        message: tx.homeError ?? wallets.error ?? 'Terjadi kesalahan.',
        onRetry: () => refreshAllData(context),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => refreshAllData(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: [
            BalanceCard(balance: wallets.totalBalance),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Pemasukan bulan ini',
                    amount: tx.monthSummary.totalIncome,
                    icon: Icons.arrow_downward_rounded,
                    color: AppColors.income,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Pengeluaran bulan ini',
                    amount: tx.monthSummary.totalExpense,
                    icon: Icons.arrow_upward_rounded,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BudgetProgress(
              spent: tx.monthSummary.totalExpense,
              budget: profile.monthlyBudget,
              onSetBudget: () => context.go('/profile'),
            ),
            const SizedBox(height: 20),
            const _SectionTitle(title: 'Dompet'),
            const SizedBox(height: 8),
            if (wallets.wallets.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada dompet. Tambahkan di menu Profil.'),
                ),
              )
            else
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: wallets.wallets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => WalletCard(wallet: wallets.wallets[i]),
                ),
              ),
            const SizedBox(height: 20),
            _SectionTitle(
              title: 'Transaksi Terbaru',
              actionLabel: 'Lihat semua',
              onAction: () => context.go('/history'),
            ),
            const SizedBox(height: 8),
            if (tx.recent.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  height: 220,
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada transaksi',
                    message:
                        'Ketuk tombol + di bawah untuk mencatat pemasukan atau pengeluaran pertamamu.',
                  ),
                ),
              )
            else
              for (final t in tx.recent)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TransactionTile(
                    transaction: t,
                    onTap: () => context.push('/transaksi/ubah', extra: t),
                  ),
                ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${profile.firstName} 👋',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            Text(
              'Kelola keuanganmu hari ini',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        toolbarHeight: 68,
      ),
      body: body,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}
