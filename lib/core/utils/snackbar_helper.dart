import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Helper untuk menampilkan SnackBar yang konsisten
class AppSnack {
  AppSnack._();

  static void show(BuildContext context, String message, {bool error = false}) {
    showOn(ScaffoldMessenger.of(context), message, error: error);
  }

  /// Dipakai setelah async gap: ambil messenger lebih dulu sebelum `await`
  static void showOn(
    ScaffoldMessengerState messenger,
    String message, {
    bool error = false,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppColors.expense : null,
        ),
      );
  }
}

