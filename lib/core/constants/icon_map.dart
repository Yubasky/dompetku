import 'package:flutter/material.dart';

/// Peta dari nama_ikon (string dari database) ke IconData Material
const Map<String, IconData> iconMap = {
  // Dompet
  'wallet': Icons.account_balance_wallet,
  'money': Icons.payments_outlined,
  'account_balance': Icons.account_balance,
  'phone_android': Icons.phone_android,
  'credit_card': Icons.credit_card,

  // Kategori pemasukan
  'payments': Icons.payments,
  'savings': Icons.savings,
  'card_giftcard': Icons.card_giftcard,
  'store': Icons.store,
  'redeem': Icons.redeem,

  // Kategori pengeluaran
  'restaurant': Icons.restaurant,
  'directions_car': Icons.directions_car,
  'shopping_bag': Icons.shopping_bag,
  'receipt_long': Icons.receipt_long,
  'sports_esports': Icons.sports_esports,
  'local_hospital': Icons.local_hospital,
  'school': Icons.school,

  // Tambahan untuk kategori kustom
  'home': Icons.home,
  'pets': Icons.pets,
  'flight': Icons.flight,
  'fitness_center': Icons.fitness_center,
  'local_cafe': Icons.local_cafe,
  'movie': Icons.movie,
  'work': Icons.work,
  'book': Icons.menu_book,
  'bolt': Icons.bolt,
  'wifi': Icons.wifi,

  // Umum
  'more_horiz': Icons.more_horiz,
  'category': Icons.category,
};

/// Pilihan ikon untuk dompet
const List<String> walletIconKeys = [
  'wallet',
  'money',
  'account_balance',
  'phone_android',
  'credit_card',
  'savings',
];

/// Pilihan ikon untuk kategori kustom
const List<String> categoryIconKeys = [
  'payments',
  'savings',
  'card_giftcard',
  'store',
  'redeem',
  'restaurant',
  'directions_car',
  'shopping_bag',
  'receipt_long',
  'sports_esports',
  'local_hospital',
  'school',
  'home',
  'pets',
  'flight',
  'fitness_center',
  'local_cafe',
  'movie',
  'work',
  'book',
  'bolt',
  'wifi',
  'more_horiz',
  'category',
];

/// Pilihan warna kategori kustom (format #RRGGBB)
const List<String> categoryColorPalette = [
  '#10B981',
  '#3B82F6',
  '#8B5CF6',
  '#F59E0B',
  '#EC4899',
  '#EF4444',
  '#F97316',
  '#06B6D4',
  '#14B8A6',
  '#6366F1',
  '#84CC16',
  '#6B7280',
];

/// Ambil IconData dari nama, fallback ke ikon default
IconData getIconData(String iconName) {
  return iconMap[iconName] ?? Icons.category;
}
