import '../core/constants/app_constants.dart';
import '../core/utils/parsers.dart';

/// Transaksi (tabel `transaksi`) beserta info kategori & dompet hasil join
class TransactionModel {
  final String id;
  final String userId;
  final String walletId;
  final String categoryId;
  final String type;
  final double amount;
  final String note;
  final DateTime date;
  final String categoryName;
  final String categoryIconName;
  final String categoryColorHex;
  final String walletName;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.walletId,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
    this.categoryName = 'Tanpa kategori',
    this.categoryIconName = 'category',
    this.categoryColorHex = '#6B7280',
    this.walletName = '',
  });

  bool get isIncome => type == AppConstants.typeIncome;

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final cat = json['kategori'];
    final wal = json['dompet'];
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      userId: json['pengguna_id']?.toString() ?? '',
      walletId: json['dompet_id']?.toString() ?? '',
      categoryId: json['kategori_id']?.toString() ?? '',
      type: json['tipe']?.toString() ?? AppConstants.typeExpense,
      amount: parseDouble(json['jumlah']),
      note: json['catatan']?.toString() ?? '',
      date: parseDate(json['tanggal_transaksi']),
      categoryName: cat is Map
          ? cat['nama']?.toString() ?? 'Tanpa kategori'
          : 'Tanpa kategori',
      categoryIconName:
          cat is Map ? cat['nama_ikon']?.toString() ?? 'category' : 'category',
      categoryColorHex:
          cat is Map ? cat['kode_warna']?.toString() ?? '#6B7280' : '#6B7280',
      walletName: wal is Map ? wal['nama']?.toString() ?? '' : '',
    );
  }

  /// Data yang dikirim ke database
  Map<String, dynamic> toJson() => {
        'id': id,
        'pengguna_id': userId,
        'dompet_id': walletId,
        'kategori_id': categoryId,
        'tipe': type,
        'jumlah': amount,
        'catatan': note,
        'tanggal_transaksi': formatDbDate(date),
      };

  TransactionModel copyWith({
    String? id,
    String? userId,
    String? walletId,
    String? categoryId,
    String? type,
    double? amount,
    String? note,
    DateTime? date,
    String? categoryName,
    String? categoryIconName,
    String? categoryColorHex,
    String? walletName,
  }) =>
      TransactionModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        walletId: walletId ?? this.walletId,
        categoryId: categoryId ?? this.categoryId,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        note: note ?? this.note,
        date: date ?? this.date,
        categoryName: categoryName ?? this.categoryName,
        categoryIconName: categoryIconName ?? this.categoryIconName,
        categoryColorHex: categoryColorHex ?? this.categoryColorHex,
        walletName: walletName ?? this.walletName,
      );
}
