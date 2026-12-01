import 'package:flutter/material.dart';

/// Peta dari icon_name (string dari database) ke IconData Material
const Map&lt;String, IconData&gt; iconMap = {
  // Dompet
  'wallet': Icons.account_balance_wallet,
  'money': Icons.money,
  'account_balance': Icons.account_balance,
  'phone_android': Icons.phone_android,
  'credit_card': Icons.credit_card,

  // Kategori Income
  'payments': Icons.payments,
  'savings': Icons.savings,
  'card_giftcard': Icons.card_giftcard,
  'store': Icons.store,
  'redeem': Icons.redeem,

  // Kategori Expense
  'restaurant': Icons.restaurant,
  'directions_car': Icons.directions_car,
  'shopping_bag': Icons.shopping_bag,
  'receipt_long': Icons.receipt_long,
  'sports_esports': Icons.sports_esports,
  'local_hospital': Icons.local_hospital,
  'school': Icons.school,

  // Umum
  'more_horiz': Icons.more_horiz,
  'category': Icons.category,
};

/// Ambil IconData dari nama, fallback ke icon default
IconData getIconData(String iconName) {
  return iconMap[iconName] ?? Icons.help_outline;
}
