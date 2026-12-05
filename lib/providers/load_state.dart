import 'package:flutter/foundation.dart';

import '../core/utils/error_mapper.dart';

/// State eksplisit untuk proses muat data
enum LoadState { idle, loading, success, error }

/// Dasar semua provider: menyimpan error aksi + helper menjalankan aksi
abstract class BaseProvider extends ChangeNotifier {
  String? _actionError;

  /// Pesan error dari aksi terakhir (tambah/ubah/hapus)
  String? get actionError => _actionError;

  /// Jalankan [action]; kembalikan `true` bila sukses.
  /// Bila gagal, pesan tersimpan di [actionError].
  Future<bool> runAction(Future<void> Function() action) async {
    _actionError = null;
    try {
      await action();
      return true;
    } catch (e) {
      _actionError = mapException(e).message;
      notifyListeners();
      return false;
    }
  }
}

