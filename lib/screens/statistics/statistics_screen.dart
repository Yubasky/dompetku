import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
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
import '../../widgets/responsive_body.dart';
import '../../widgets/summary_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatisticsProvider>();
    final s = S.of(context);

    Widget body;
    if ((stats.state == LoadState.idle || stats.state == LoadState.loading) &&
        !stats.hasData) {
      body = const LoadingView(message: 'Menyiapkan statistik...');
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
      final net = stats.summary.net;
      final netColor = net >= 0
          ? AppColors.incomeColor(context)
          : AppColors.expenseColor(context);

      body = RefreshIndicator(
        onRefresh: stats.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
          children: [
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: s.income,
                    amount: stats.summary.totalIncome,
                    icon: Icons.south_west_rounded,
                    color: AppColors.incomeColor(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: s.expense,
                    amount: stats.summary.totalExpense,
                    icon: Icons.north_east_rounded,
                    color: AppColors.expenseColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: netColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        net >= 0
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 18,
                        color: netColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.cashflowNet,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${net >= 0 ? '+' : '-'}${formatRupiah(net.abs())}',
                      style: TextStyle(
                        color: netColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.expenseByCategory,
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
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.cashflow,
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
                          segments: [
                            ButtonSegment(value: false, label: Text(s.daily)),
                            ButtonSegment(value: true, label: Text(s.weekly)),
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
      appBar: AppBar(title: ResponsiveBody(child: Text(s.statsTitle))),
      body: ResponsiveBody(
        child: Column(
          children: [
            _PeriodSelector(stats: stats),
            Expanded(child: body),
          ],
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder(context)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Bulan sebelumnya',
              onPressed: stats.previousMonth,
              icon: const Icon(Icons.chevron_left_rounded),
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
              icon: const Icon(Icons.calendar_month_rounded, size: 18),
              label: Text(
                label,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Bulan berikutnya',
              onPressed: stats.nextMonth,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
