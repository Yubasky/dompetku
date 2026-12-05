import 'package:flutter/material.dart';

/// Palet warna Emerald Mint Fintech untuk DompetKu (light & dark)
class AppColors {
  AppColors._();

  // Warna merek utama (Emerald Mint)
  static const Color seedColor = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF064E3B);
  static const Color emeraldDeep = Color(0xFF047857);
  static const Color emerald = Color(0xFF059669);
  static const Color mint = Color(0xFF10B981);
  static const Color mintLight = Color(0xFF34D399);
  static const Color mintSoft = Color(0xFFECFDF5);
  static const Color mintBorder = Color(0xFFA7F3D0);

  // Permukaan & batas (Light)
  static const Color lightBackground = Color(0xFFF4F8F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE3ECE8);
  static const Color lightMutedText = Color(0xFF64748B);

  // Permukaan & batas (Dark)
  static const Color darkBackground = Color(0xFF0A1210);
  static const Color darkSurface = Color(0xFF131F1B);
  static const Color darkSurfaceElevated = Color(0xFF192823);
  static const Color darkBorder = Color(0xFF22352E);
  static const Color darkMutedText = Color(0xFF94A3B8);

  // Warna semantik (terbaca di light & dark)
  static const Color income = Color(0xFF059669);
  static const Color incomeDark = Color(0xFF34D399);
  static const Color expense = Color(0xFFE11D48);
  static const Color expenseDark = Color(0xFFFB7185);
  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);

  // Budget progress
  static const Color budgetSafe = Color(0xFF059669);
  static const Color budgetWarning = Color(0xFFD97706);
  static const Color budgetDanger = Color(0xFFE11D48);

  // Gradien utama (kartu saldo, splash, header auth/profil)
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF064E3B), Color(0xFF059669), Color(0xFF10B981)],
    stops: [0.0, 0.58, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    colors: [Color(0xFF042F2E), Color(0xFF065F46), Color(0xFF059669)],
    stops: [0.0, 0.6, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Warna pemasukan adaptif sesuai tema
  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;

  /// Warna pengeluaran adaptif sesuai tema
  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  /// Warna peringatan adaptif sesuai tema
  static Color warningColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? warningDark : warning;

  /// Warna batas kartu adaptif
  static Color cardBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkBorder
          : lightBorder;

  /// Gradien hero adaptif
  static LinearGradient adaptiveHero(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? heroGradientDark
          : heroGradient;
}
