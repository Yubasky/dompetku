import '../models/wallet.dart';
import 'connectivity_service.dart';
import 'supabase_client.dart';

/// Repository dompet
class WalletService {
  Future<List<Wallet>> fetchAll() {
    return ConnectivityService.guard<List<Wallet>>(() async {
      final data =
          await supabase.from(Tables.dompet).select().order('dibuat_pada');
      return data.map((e) => Wallet.fromJson(e)).toList();
    });
  }

  Future<void> add({required String name, required String iconName}) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.dompet).insert({
        'pengguna_id': requireUserId(),
        'nama': name,
        'nama_ikon': iconName,
      });
    });
  }

  Future<void> update({
    required String id,
    required String name,
    required String iconName,
  }) {
    return ConnectivityService.guard<void>(() async {
      await supabase
          .from(Tables.dompet)
          .update({'nama': name, 'nama_ikon': iconName}).eq('id', id);
    });
  }

  Future<void> delete(String id) {
    return ConnectivityService.guard<void>(() async {
      await supabase.from(Tables.dompet).delete().eq('id', id);
    });
  }
}
