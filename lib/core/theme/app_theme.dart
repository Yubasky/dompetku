import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Pilihan jenis huruf aplikasi
enum AppFontOption {
  system(id: 'system', label: 'Sistem (Default)'),
  plusJakarta(id: 'plusJakarta', label: 'Plus Jakarta Sans'),
  poppins(id: 'poppins', label: 'Poppins'),
  inter(id: 'inter', label: 'Inter'),
  nunito(id: 'nunito', label: 'Nunito');

  final String id;
  final String label;

  const AppFontOption({required this.id, required this.label});

  static AppFontOption fromId(String? id) {
    return AppFontOption.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AppFontOption.plusJakarta,
    );
  }
}

/// Pilihan ukuran teks aplikasi
enum AppFontScaleOption {
  small(id: 'small', scale: 0.90, labelId: 'Kecil', labelEn: 'Small'),
  normal(id: 'normal', scale: 1.00, labelId: 'Normal', labelEn: 'Normal'),
  large(id: 'large', scale: 1.12, labelId: 'Besar', labelEn: 'Large'),
  extraLarge(
    id: 'extraLarge',
    scale: 1.24,
    labelId: 'Ekstra Besar',
    labelEn: 'Extra Large',
  );

  final String id;
  final double scale;
  final String labelId;
  final String labelEn;

  const AppFontScaleOption({
    required this.id,
    required this.scale,
    required this.labelId,
    required this.labelEn,
  });

  static AppFontScaleOption fromId(String? id) {
    return AppFontScaleOption.values.firstWhere(
      (e) => e.id == id,
      orElse: () => AppFontScaleOption.normal,
    );
  }
}

/// Pembangun ThemeData dinamis berdasarkan palet warna, mode gelap, dan font
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => build(
        brightness: Brightness.light,
        preset: AppColorPreset.emerald,
        font: AppFontOption.plusJakarta,
      );

  static ThemeData get darkTheme => build(
        brightness: Brightness.dark,
        preset: AppColorPreset.emerald,
        font: AppFontOption.plusJakarta,
      );

  static String? _fontFamilyName(AppFontOption font) {
    return switch (font) {
      AppFontOption.system => null,
      AppFontOption.plusJakarta => GoogleFonts.plusJakartaSans().fontFamily,
      AppFontOption.poppins => GoogleFonts.poppins().fontFamily,
      AppFontOption.inter => GoogleFonts.inter().fontFamily,
      AppFontOption.nunito => GoogleFonts.nunito().fontFamily,
    };
  }

  static TextStyle? previewStyle(AppFontOption font, TextStyle? base) {
    return switch (font) {
      AppFontOption.system => base,
      AppFontOption.plusJakarta =>
        GoogleFonts.plusJakartaSans(textStyle: base),
      AppFontOption.poppins => GoogleFonts.poppins(textStyle: base),
      AppFontOption.inter => GoogleFonts.inter(textStyle: base),
      AppFontOption.nunito => GoogleFonts.nunito(textStyle: base),
    };
  }

  static ThemeData build({
    required Brightness brightness,
    required AppColorPreset preset,
    required AppFontOption font,
  }) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: preset.primary,
      brightness: brightness,
      primary: isDark ? preset.primaryDarkMode : preset.primary,
      onPrimary: isDark ? const Color(0xFF0A1215) : Colors.white,
      surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      error: isDark ? AppColors.expenseDark : AppColors.expense,
    );

    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedColor =
        isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final inputFill =
        isDark ? AppColors.darkSurfaceElevated : const Color(0xFFF8FAFC);

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: _fontFamilyName(font),
    );
    final textTheme = baseTheme.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    final heroGradient = isDark
        ? LinearGradient(
            colors: [
              Color.lerp(preset.deep, Colors.black, 0.35) ?? preset.deep,
              preset.deep,
              preset.primary,
            ],
            stops: const [0.0, 0.55, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : LinearGradient(
            colors: [preset.deep, preset.primary, preset.accent],
            stops: const [0.0, 0.56, 1.0],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _fontFamilyName(font),
      textTheme: textTheme,
      scaffoldBackgroundColor: bgColor,
      extensions: [
        DompetKuThemeExt(
          heroGradient: heroGradient,
          primaryAccent: preset.primary,
          cardBorder: borderColor,
          mutedText: mutedColor,
        ),
      ],
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: scheme.onSurface),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TextStyle(color: mutedColor, fontWeight: FontWeight.w400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: borderColor)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: borderColor),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: scheme.primary.withValues(alpha: 0.15),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: preset.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
      ),
    );
  }
}
