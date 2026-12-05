import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/error_mapper.dart';

/// Akses ke klien Supabase (sudah diinisialisasi di main.dart)
SupabaseClient get supabase => Supabase.instance.client;

/// Nama tabel di database
class Tables {
  Tables._();

  static const String profil = 'profil';
  static const String dompet = 'dompet';
  static const String kategori = 'kategori';
  static const String transaksi = 'transaksi';
}

/// ID pengguna yang sedang login, atau lempar exception jika sesi habis
String requireUserId() {
  final id = supabase.auth.currentUser?.id;
  if (id == null) {
    throw const AppException('Sesi berakhir. Silakan masuk kembali.');
  }
  return id;
}
