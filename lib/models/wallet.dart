import '../core/utils/parsers.dart';

/// Dompet milik pengguna (tabel `dompet`)
class Wallet {
  final String id;
  final String userId;
  final String name;
  final double balance;
  final String iconName;

  const Wallet({
    required this.id,
    required this.userId,
    required this.name,
    required this.balance,
    required this.iconName,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        id: json['id']?.toString() ?? '',
        userId: json['pengguna_id']?.toString() ?? '',
        name: json['nama']?.toString() ?? '',
        balance: parseDouble(json['saldo']),
        iconName: json['nama_ikon']?.toString() ?? 'wallet',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'pengguna_id': userId,
        'nama': name,
        'saldo': balance,
        'nama_ikon': iconName,
      };

  Wallet copyWith({
    String? id,
    String? userId,
    String? name,
    double? balance,
    String? iconName,
  }) =>
      Wallet(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        balance: balance ?? this.balance,
        iconName: iconName ?? this.iconName,
      );
}
