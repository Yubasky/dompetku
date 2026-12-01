import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Exception kustom untuk pesan error ramah pengguna
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Peta exception Supabase/jaringan menjadi pesan Bahasa Indonesia
AppException mapException(Object error) {
  if (error is AuthException) {
    return AppException(_mapAuthError(error.message));
  }
  if (error is PostgrestException) {
    return AppException(_mapPostgrestError(error.message));
  }
  if (error is SocketException) {
    return const AppException('Tidak ada koneksi internet. Periksa jaringan Anda.');
  }
  if (error is AppException) {
    return error;
  }
  return AppException('Terjadi kesalahan: ${error.toString()}');
}

String _mapAuthError(String message) {
  final lower = message.toLowerCase();
  if (lower.contains('invalid login credentials') ||
      lower.contains('invalid_credentials')) {
    return 'Email atau kata sandi salah.';
  }
  if (lower.contains('email not confirmed')) {
    return 'Email belum diverifikasi. Periksa kotak masuk Anda.';
  }
  if (lower.contains('user already registered')) {
    return 'Email sudah terdaftar. Silakan masuk.';
  }
  if (lower.contains('signup is disabled')) {
    return 'Pendaftaran sedang tidak tersedia.';
  }
  if (lower.contains('email rate limit exceeded')) {
    return 'Terlalu banyak percobaan. Coba lagi nanti.';
  }
  return 'Kesalahan autentikasi: $message';
}

String _mapPostgrestError(String message) {
  final lower = message.toLowerCase();
  if (lower.contains('unique') || lower.contains('duplicate')) {
    return 'Data sudah ada. Gunakan nama yang berbeda.';
  }
  if (lower.contains('foreign key') || lower.contains('violates')) {
    return 'Data terkait tidak ditemukan atau sedang digunakan.';
  }
  if (lower.contains('row-level security') || lower.contains('rls')) {
    return 'Anda tidak memiliki akses ke data ini.';
  }
  if (lower.contains('saldo dompet tidak boleh')) {
    return message;
  }
  return 'Kesalahan database: $message';
}
