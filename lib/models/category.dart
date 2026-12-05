import '../core/constants/app_constants.dart';

/// Kategori transaksi (tabel `kategori`). `userId == null` berarti kategori bawaan sistem.
class Category {
  final String id;
  final String? userId;
  final String name;
  final String type;
  final String iconName;
  final String colorHex;

  const Category({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.iconName,
    required this.colorHex,
  });

  bool get isSystem => userId == null;
  bool get isIncome => type == AppConstants.typeIncome;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id']?.toString() ?? '',
        userId: json['pengguna_id']?.toString(),
        name: json['nama']?.toString() ?? '',
        type: json['tipe']?.toString() ?? AppConstants.typeExpense,
        iconName: json['nama_ikon']?.toString() ?? 'category',
        colorHex: json['kode_warna']?.toString() ?? '#6B7280',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'pengguna_id': userId,
        'nama': name,
        'tipe': type,
        'nama_ikon': iconName,
        'kode_warna': colorHex,
      };

  Category copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    String? iconName,
    String? colorHex,
  }) =>
      Category(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        type: type ?? this.type,
        iconName: iconName ?? this.iconName,
        colorHex: colorHex ?? this.colorHex,
      );
}
