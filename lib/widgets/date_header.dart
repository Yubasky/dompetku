import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';

/// Header tanggal di riwayat + pill subtotal harian (pemasukan - pengeluaran)
class DateHeader extends StatelessWidget {
  final DateTime date;
  final double subtotal;

  const DateHeader({super.key, required this.date, required this.subtotal});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = subtotal >= 0
        ? AppColors.incomeColor(context)
        : AppColors.expenseColor(context);
    final sign = subtotal > 0 ? '+' : (subtotal < 0 ? '-' : '');

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              formatTanggalLengkap(date),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.darkMutedText
                    : AppColors.lightMutedText,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$sign${formatRupiah(subtotal.abs())}',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
