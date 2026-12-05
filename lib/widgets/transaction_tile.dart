import 'package:flutter/material.dart';

import '../core/constants/icon_map.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/color_utils.dart';
import '../core/utils/formatters.dart';
import '../models/transaction_model.dart';

/// Satu baris transaksi
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;

  const TransactionTile({super.key, required this.transaction, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(transaction.categoryColorHex);
    final amountColor =
        transaction.isIncome ? AppColors.income : AppColors.expense;
    final sign = transaction.isIncome ? '+' : '-';
    final subtitle = transaction.note.isEmpty
        ? transaction.walletName
        : '${transaction.note} • ${transaction.walletName}';

    return Card(
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(getIconData(transaction.categoryIconName), color: color),
        ),
        title: Text(
          transaction.categoryName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$sign${formatRupiah(transaction.amount)}',
              style: TextStyle(
                color: amountColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
