import 'package:flutter/material.dart';

/// Pilihan palet warna tema aplikasi
enum AppColorPreset {
  emerald(
    id: 'emerald',
    labelId: 'Emerald Mint',
    labelEn: 'Emerald Mint',
    primary: Color(0xFF059669),
    primaryDarkMode: Color(0xFF34D399),
    deep: Color(0xFF064E3B),
    accent: Color(0xFF10B981),
  ),
  ocean(
    id: 'ocean',
    labelId: 'Biru Samudra',
    labelEn: 'Royal Ocean',
    primary: Color(0xFF1D4ED8),
    primaryDarkMode: Color(0xFF60A5FA),
    deep: Color(0xFF1E3A8A),
    accent: Color(0xFF3B82F6),
  ),
  violet(
    id: 'violet',
    labelId: 'Ungu Elegan',
    labelEn: 'Midnight Violet',
    primary: Color(0xFF6D28D9),
    primaryDarkMode: Color(0xFFA78BFA),
    deep: Color(0xFF4C1D95),
    accent: Color(0xFF8B5CF6),
  ),
  coral(
    id: 'coral',
    labelId: 'Merah Koral',
    labelEn: 'Sunset Rose',
    primary: Color(0xFFE11D48),
    primaryDarkMode: Color(0xFFFB7185),
    deep: Color(0xFF881337),
    accent: Color(0xFFF43F5E),
  ),
  amber(
    id: 'amber',
    labelId: 'Emas Hangat',
    labelEn: 'Amber Gold',
    primary: Color(0xFFD97706),
    primaryDarkMode: Color(0xFFFBBF24),
    deep: Color(0xFF78350F),
    accent: Color(0xFFF59E0B),
  );

  final String id;
  final String labelId;
  final String labelEn;
  final Color primary;
  final Color primaryDarkMode;
  final Color deep;
  final Color accent;

  const AppColorPreset({
    required this.id,
    required this.labelId,
    required this.labelEn,
    required this.primary,
    required this.primaryDarkMode,
    required this.deep,
    required this.accent,
  });

  static AppColorPreset fromId(String? id) {
    return AppColorPreset.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AppColorPreset.emerald,
    );
  }
}

/// Extension tema untuk membawa gradien hero & warna batas dinamis
@immutable
class DompetKuThemeExt extends ThemeExtension<DompetKuThemeExt> {
  final LinearGradient heroGradient;
  final Color primaryAccent;
  final Color cardBorder;
  final Color mutedText;

  const DompetKuThemeExt({
    required this.heroGradient,
    required this.primaryAccent,
    required this.cardBorder,
    required this.mutedText,
  });

  @override
  DompetKuThemeExt copyWith({
    LinearGradient? heroGradient,
    Color? primaryAccent,
    Color? cardBorder,
    Color? mutedText,
  }) {
    return DompetKuThemeExt(
      heroGradient: heroGradient ?? this.heroGradient,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
    );
  }

  @override
  DompetKuThemeExt lerp(ThemeExtension<DompetKuThemeExt>? other, double t) {
    if (other is! DompetKuThemeExt) return this;
    return DompetKuThemeExt(
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t) ??
          heroGradient,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t) ??
          primaryAccent,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
    );
  }
}

/// Palet warna dinamis untuk DompetKu (light & dark)
class AppColors {
  AppColors._();

  static const Color seedColor = Color(0xFF059669);
  static const Color emerald = Color(0xFF059669);

  // Permukaan & batas (Light)
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightMutedText = Color(0xFF64748B);

  // Permukaan & batas (Dark)
  static const Color darkBackground = Color(0xFF0B1114);
  static const Color darkSurface = Color(0xFF131D22);
  static const Color darkSurfaceElevated = Color(0xFF1A262D);
  static const Color darkBorder = Color(0xFF24333B);
  static const Color darkMutedText = Color(0xFF94A3B8);

  // Warna semantik
  static const Color income = Color(0xFF059669);
  static const Color incomeDark = Color(0xFF34D399);
  static const Color expense = Color(0xFFE11D48);
  static const Color expenseDark = Color(0xFFFB7185);
  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF064E3B), Color(0xFF059669), Color(0xFF10B981)],
    stops: [0.0, 0.58, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color incomeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? incomeDark : income;

  static Color expenseColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? expenseDark : expense;

  static Color warningColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? warningDark : warning;

  static Color cardBorder(BuildContext context) {
    final ext = Theme.of(context).extension<DompetKuThemeExt>();
    if (ext != null) return ext.cardBorder;
    return Theme.of(context).brightness == Brightness.dark
        ? darkBorder
        : lightBorder;
  }

  static Color mutedText(BuildContext context) {
    final ext = Theme.of(context).extension<DompetKuThemeExt>();
    if (ext != null) return ext.mutedText;
    return Theme.of(context).brightness == Brightness.dark
        ? darkMutedText
        : lightMutedText;
  }

  static LinearGradient adaptiveHero(BuildContext context) {
    final ext = Theme.of(context).extension<DompetKuThemeExt>();
    return ext?.heroGradient ?? heroGradient;
  }

  static Color accentColor(BuildContext context) {
    final ext = Theme.of(context).extension<DompetKuThemeExt>();
    return ext?.primaryAccent ?? Theme.of(context).colorScheme.primary;
  }
}
