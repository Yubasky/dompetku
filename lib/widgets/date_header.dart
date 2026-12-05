import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';

/// Header tanggal di riwayat + subtotal harian (pemasukan - pengeluaran)
class DateHeader extends StatelessWidget {
  final DateTime date;
  final double subtotal;

  const DateHeader({super.key, required this.date, required this.subtotal});

  @override
  Widget build(BuildContext context) {
    final color = subtotal >= 0 ? AppColors.income : AppColors.expense;
    final sign = subtotal > 0 ? '+' : (subtotal < 0 ? '-' : '');
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              formatTanggalLengkap(date),
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            '$sign${formatRupiah(subtotal.abs())}',
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
