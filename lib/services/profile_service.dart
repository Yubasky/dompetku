import '../models/profile.dart';
import 'connectivity_service.dart';
import 'supabase_client.dart';

/// Repository profil
class ProfileService {
  /// `null` jika baris profil belum ada
  Future<Profile?> fetch() {
    return ConnectivityService.guard<Profile?>(() async {
      final data = await supabase
          .from(Tables.profil)
          .select()
          .eq('id', requireUserId())
          .maybeSingle();
      if (data == null) return null;
      return Profile.fromJson(data);
    });
  }

  Future<void> updateName(String name) {
    return ConnectivityService.guard<void>(() async {
      await supabase
          .from(Tables.profil)
          .update({'nama_lengkap': name}).eq('id', requireUserId());
    });
  }

  Future<void> updateBudget(double budget) {
    return ConnectivityService.guard<void>(() async {
      await supabase
          .from(Tables.profil)
          .update({'anggaran_bulanan': budget}).eq('id', requireUserId());
    });
  }
}
