import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';

/// Progress bar anggaran bulanan: hijau < 80%, kuning 80-99%, merah >= 100%
class BudgetProgress extends StatelessWidget {
  final double spent;
  final double budget;
  final VoidCallback onSetBudget;

  const BudgetProgress({
    super.key,
    required this.spent,
    required this.budget,
    required this.onSetBudget,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (budget <= 0) {
      return Card(
        child: ListTile(
          onTap: onSetBudget,
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            child: Icon(Icons.flag_rounded, color: scheme.primary),
          ),
          title: const Text('Atur batas anggaran'),
          subtitle: const Text('Pantau pengeluaran bulananmu agar tidak boncos'),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
    }

    final ratio = spent / budget;
    final percent = (ratio * 100).round();
    final Color color;
    if (ratio >= 1) {
      color = AppColors.budgetDanger;
    } else if (ratio >= 0.8) {
      color = AppColors.budgetWarning;
    } else {
      color = AppColors.budgetSafe;
    }
    final remaining = budget - spent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Anggaran Bulan Ini',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '$percent%',
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 10),
            Text(
              '${formatRupiah(spent)} dari ${formatRupiah(budget)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 2),
            Text(
              remaining >= 0
                  ? 'Sisa anggaran ${formatRupiah(remaining)}'
                  : 'Melebihi anggaran ${formatRupiah(remaining.abs())}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
