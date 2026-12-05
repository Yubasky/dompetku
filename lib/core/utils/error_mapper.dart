import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Exception kustom dengan pesan ramah pengguna (Bahasa Indonesia)
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

const String _msgOffline = 'Tidak ada koneksi internet. Periksa jaringan Anda.';

/// Petakan exception Supabase/jaringan menjadi [AppException] berbahasa Indonesia
AppException mapException(Object error) {
  if (error is AppException) return error;
  if (error is AuthException) return AppException(_mapAuthError(error));
  if (error is PostgrestException) {
    return AppException(_mapPostgrestError(error));
  }
  if (error is SocketException) return const AppException(_msgOffline);

  final text = error.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('clientexception') ||
      text.contains('failed host lookup') ||
      text.contains('timeout')) {
    return const AppException(_msgOffline);
  }
  return const AppException('Terjadi kesalahan tak terduga. Silakan coba lagi.');
}

String _mapAuthError(AuthException error) {
  final lower = error.message.toLowerCase();
  if (lower.contains('invalid login credentials') ||
      lower.contains('invalid_credentials')) {
    return 'Email atau kata sandi salah.';
  }
  if (lower.contains('email not confirmed')) {
    return 'Email belum diverifikasi. Periksa kotak masuk Anda.';
  }
  if (lower.contains('already registered') ||
      lower.contains('already been registered')) {
    return 'Email sudah terdaftar. Silakan masuk.';
  }
  if (lower.contains('signup is disabled') ||
      lower.contains('signups not allowed')) {
    return 'Pendaftaran sedang tidak tersedia.';
  }
  if (lower.contains('rate limit') || lower.contains('too many')) {
    return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
  }
  if (lower.contains('password')) {
    return 'Kata sandi tidak memenuhi syarat. Gunakan minimal 8 karakter.';
  }
  if (lower.contains('socketexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('clientexception')) {
    return _msgOffline;
  }
  return 'Gagal memproses autentikasi. Silakan coba lagi.';
}

String _mapPostgrestError(PostgrestException error) {
  final lower = error.message.toLowerCase();
  final code = error.code ?? '';

  // Pesan dari trigger/fungsi di database (raise exception) sudah berbahasa Indonesia
  if (code == 'P0001') return error.message;

  if (code == '23505') return 'Data dengan nama tersebut sudah ada.';
  if (code == '23503') {
    return 'Data masih dipakai oleh data lain sehingga tidak dapat diubah/dihapus.';
  }
  if (code == '42501' || lower.contains('row-level security')) {
    return 'Anda tidak memiliki akses untuk melakukan aksi ini.';
  }
  if (code == '42P01' ||
      code == 'PGRST205' ||
      lower.contains('could not find the table') ||
      lower.contains('does not exist')) {
    return 'Tabel database belum dibuat. Jalankan file SQL migrasi di Supabase.';
  }
  if (lower.contains('jwt')) {
    return 'Sesi berakhir. Silakan masuk kembali.';
  }
  return 'Terjadi kesalahan pada database. Silakan coba lagi.';
}
