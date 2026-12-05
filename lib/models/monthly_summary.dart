import '../core/utils/parsers.dart';

/// Total per kategori (hasil RPC `ambil_ringkasan_bulanan`)
class CategoryTotal {
  final String categoryId;
  final String name;
  final String iconName;
  final String colorHex;
  final String type;
  final double total;

  const CategoryTotal({
    required this.categoryId,
    required this.name,
    required this.iconName,
    required this.colorHex,
    required this.type,
    required this.total,
  });

  factory CategoryTotal.fromJson(Map<String, dynamic> json) => CategoryTotal(
        categoryId: json['kategori_id']?.toString() ?? '',
        name: json['nama_kategori']?.toString() ?? '',
        iconName: json['nama_ikon']?.toString() ?? 'category',
        colorHex: json['kode_warna']?.toString() ?? '#6B7280',
        type: json['tipe']?.toString() ?? '',
        total: parseDouble(json['total']),
      );
}

/// Ringkasan satu bulan
class MonthlySummary {
  final double totalIncome;
  final double totalExpense;
  final List<CategoryTotal> perCategory;

  const MonthlySummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.perCategory,
  });

  const MonthlySummary.empty()
      : totalIncome = 0,
        totalExpense = 0,
        perCategory = const [];

  double get net => totalIncome - totalExpense;

  /// Kategori pengeluaran, diurutkan dari terbesar
  List<CategoryTotal> get expenseCategories {
    final list = perCategory
        .where((c) => c.type == 'pengeluaran' && c.total > 0)
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    return list;
  }

  factory MonthlySummary.fromJson(Map<String, dynamic> json) {
    final raw = json['per_kategori'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => CategoryTotal.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <CategoryTotal>[];
    return MonthlySummary(
      totalIncome: parseDouble(json['total_pemasukan']),
      totalExpense: parseDouble(json['total_pengeluaran']),
      perCategory: items,
    );
  }
}

/// Arus kas satu hari (hasil RPC `ambil_arus_kas_harian`)
class DailyFlow {
  final int day;
  final double income;
  final double expense;

  const DailyFlow({
    required this.day,
    required this.income,
    required this.expense,
  });

  factory DailyFlow.fromJson(Map<String, dynamic> json) => DailyFlow(
        day: (json['hari'] is num) ? (json['hari'] as num).toInt() : 0,
        income: parseDouble(json['pemasukan']),
        expense: parseDouble(json['pengeluaran']),
      );
}
