/// Profil pengguna (tabel `profil`)
class Profile {
  final String id;
  final String fullName;
  final double monthlyBudget;

  const Profile({
    required this.id,
    required this.fullName,
    required this.monthlyBudget,
  });

  /// Nama depan untuk sapaan
  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Pengguna';
    return trimmed.split(' ').first;
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    final budget = json['anggaran_bulanan'];
    return Profile(
      id: json['id']?.toString() ?? '',
      fullName: json['nama_lengkap']?.toString() ?? '',
      monthlyBudget: budget is num
          ? budget.toDouble()
          : double.tryParse(budget?.toString() ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_lengkap': fullName,
        'anggaran_bulanan': monthlyBudget,
      };

  Profile copyWith({String? id, String? fullName, double? monthlyBudget}) =>
      Profile(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      );
}
