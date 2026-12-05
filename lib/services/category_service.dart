import '../core/utils/error_mapper.dart';
import '../models/category.dart';
import 'connectivity_service.dart';
import 'supabase_client.dart';

/// Repository kategori
class CategoryService {
  /// RLS otomatis mengembalikan kategori sistem + milik sendiri
  Future<List<Category>> fetchAll() {
    return ConnectivityService.guard<List<Category>>(() async {
      final data = await supabase.from(Tables.kategori).select().order('nama');
      return data.map((e) => Category.fromJson(e)).toList();
    });
  }

  Future<void> add({
    required String name,
    required String type,
    required String iconName,
    required String colorHex,
  }) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.kategori).insert({
        'pengguna_id': requireUserId(),
        'nama': name,
        'tipe': type,
        'nama_ikon': iconName,
        'kode_warna': colorHex,
      });
    });
  }

  Future<void> update({
    required String id,
    required String name,
    required String iconName,
    required String colorHex,
  }) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.kategori).update({
        'nama': name,
        'nama_ikon': iconName,
        'kode_warna': colorHex,
      }).eq('id', id);
    });
  }

  Future<void> delete(String id) {
    return ConnectivityService.guard<void>(() async {
      final used = await supabase
          .from(Tables.transaksi)
          .select('id')
          .eq('kategori_id', id)
          .limit(1);
      if (used.isNotEmpty) {
        throw const AppException(
          'Kategori tidak dapat dihapus karena sudah dipakai oleh transaksi.',
        );
      }
      await supabase.from(Tables.kategori).delete().eq('id', id);
    });
  }
}
