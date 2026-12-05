import 'package:connectivity_plus/connectivity_plus.dart';

import '../core/utils/error_mapper.dart';

/// Deteksi koneksi & pembungkus aman untuk request jaringan
class ConnectivityService {
  ConnectivityService._();

  static final Connectivity _connectivity = Connectivity();

  static Future<bool> hasConnection() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result.isNotEmpty &&
          !result.every((r) => r == ConnectivityResult.none);
    } catch (_) {
      // Jika pengecekan gagal, biarkan request yang menentukan
      return true;
    }
  }

  /// Jalankan [action]: cek koneksi lebih dulu, lalu petakan semua error
  /// menjadi [AppException] berbahasa Indonesia.
  static Future<T> guard<T>(Future<T> Function() action) async {
    if (!await hasConnection()) {
      throw const AppException(
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    }
    try {
      return await action();
    } catch (e) {
      throw mapException(e);
    }
  }
}
