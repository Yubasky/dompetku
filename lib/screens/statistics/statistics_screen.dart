import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/load_state.dart';
import '../../providers/statistics_provider.dart';
import '../../widgets/cashflow_bar_chart.dart';
import '../../widgets/category_donut_chart.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/month_year_picker.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatisticsProvider>();

    Widget body;
    if ((stats.state == LoadState.idle || stats.state == LoadState.loading) &&
        !stats.hasData) {
      body = const LoadingView();
    } else if (stats.state == LoadState.error && !stats.hasData) {
      body = ErrorView(
        message: stats.error ?? 'Terjadi kesalahan.',
        onRetry: stats.load,
      );
    } else if (!stats.hasData) {
      body = RefreshIndicator(
        onRefresh: stats.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 380,
              child: EmptyState(
                icon: Icons.pie_chart_outline_rounded,
                title: 'Belum ada data',
                message:
                    'Tidak ada transaksi pada periode ini. Pilih bulan lain atau catat transaksi baru.',
              ),
            ),
          ],
        ),
      );
    } else {
      final expenses = stats.summary.expenseCategories;
      body = RefreshIndicator(
        onRefresh: stats.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: _TotalBox(
                    label: 'Pemasukan',
                    amount: stats.summary.totalIncome,
                    color: AppColors.income,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TotalBox(
                    label: 'Pengeluaran',
                    amount: stats.summary.totalExpense,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengeluaran per Kategori',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    if (expenses.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text('Belum ada pengeluaran bulan ini.'),
                        ),
                      )
                    else
                      CategoryDonutChart(data: expenses),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Arus Kas',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        SegmentedButton<bool>(
                          showSelectedIcon: false,
                          style: const ButtonStyle(
                            visualDensity: VisualDensity.compact,
                          ),
                          segments: const [
                            ButtonSegment(value: false, label: Text('Harian')),
                            ButtonSegment(value: true, label: Text('Mingguan')),
                          ],
                          selected: {stats.weekly},
                          onSelectionChanged: (s) => stats.setWeekly(s.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CashflowBarChart(points: stats.bars),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: Column(
        children: [
          _PeriodSelector(stats: stats),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  final StatisticsProvider stats;

  const _PeriodSelector({required this.stats});

  @override
  Widget build(BuildContext context) {
    final label = formatBulanTahun(DateTime(stats.year, stats.month));
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            onPressed: stats.previousMonth,
            icon: const Icon(Icons.chevron_left),
          ),
          TextButton.icon(
            onPressed: () async {
              final picked = await showMonthYearPicker(
                context,
                year: stats.year,
                month: stats.month,
              );
              if (picked != null) {
                await stats.setPeriod(picked.year, picked.month);
              }
            },
            icon: const Icon(Icons.calendar_month),
            label: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            onPressed: stats.nextMonth,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _TotalBox extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _TotalBox({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatRupiah(amount),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
