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
import '../../widgets/responsive_body.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/wallet_card.dart';

/// Dashboard: saldo, ringkasan bulan ini, anggaran, dompet, transaksi terbaru
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final wallets = context.watch<WalletProvider>();
    final tx = context.watch<TransactionProvider>();
    final profile = context.watch<ProfileProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final firstLoad = (tx.homeState == LoadState.idle ||
            tx.homeState == LoadState.loading) &&
        tx.recent.isEmpty &&
        wallets.wallets.isEmpty;
    final failed = tx.homeState == LoadState.error &&
        tx.recent.isEmpty &&
        wallets.wallets.isEmpty;

    Widget body;
    if (firstLoad) {
      body = const LoadingView(message: 'Memuat ringkasan keuangan...');
    } else if (failed) {
      body = ErrorView(
        message: tx.homeError ?? wallets.error ?? 'Terjadi kesalahan.',
        onRetry: () => refreshAllData(context),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => refreshAllData(context),
        child: ResponsiveBody(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
            children: [
              BalanceCard(
                balance: wallets.totalBalance,
                monthlyIncome: tx.monthSummary.totalIncome,
                monthlyExpense: tx.monthSummary.totalExpense,
              ),
              const SizedBox(height: 14),
              BudgetProgress(
                spent: tx.monthSummary.totalExpense,
                budget: profile.monthlyBudget,
                onSetBudget: () => context.go('/profile'),
              ),
              const SizedBox(height: 22),
              _SectionTitle(
                title: 'Dompet Saya',
                actionLabel: 'Kelola',
                onAction: () => context.push('/dompet'),
              ),
              const SizedBox(height: 10),
              if (wallets.wallets.isEmpty)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: scheme.primary,
                    ),
                    title: const Text('Belum ada dompet'),
                    subtitle: const Text('Ketuk untuk menambahkan dompet baru'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/dompet'),
                  ),
                )
              else
                SizedBox(
                  height: 112,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: wallets.wallets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => WalletCard(
                      wallet: wallets.wallets[i],
                      onTap: () => context.push('/dompet'),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              _SectionTitle(
                title: 'Transaksi Terbaru',
                actionLabel: 'Lihat semua',
                onAction: () => context.go('/history'),
              ),
              const SizedBox(height: 10),
              if (tx.recent.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum ada transaksi',
                      message:
                          'Ketuk tombol + di bawah untuk mencatat pemasukan atau pengeluaran pertamamu.',
                      actionLabel: 'Catat sekarang',
                      onAction: () => context.push('/transaksi/tambah'),
                    ),
                  ),
                )
              else
                for (final t in tx.recent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TransactionTile(
                      transaction: t,
                      onTap: () => context.push('/transaksi/ubah', extra: t),
                    ),
                  ),
            ],
          ),
        ),
      );
    }

    final initial = profile.firstName.characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 74,
        title: ResponsiveBody(
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.go('/profile'),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.adaptiveHero(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _greeting(),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkMutedText
                            : AppColors.lightMutedText,
                      ),
                    ),
                    Text(
                      profile.firstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang data',
                style: IconButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightSurface,
                  side: BorderSide(color: AppColors.cardBorder(context)),
                ),
                onPressed: () => refreshAllData(context),
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ],
          ),
        ),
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
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
