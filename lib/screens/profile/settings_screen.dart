import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/responsive_body.dart';

/// Layar Pengaturan Tampilan & Bahasa: bahasa, mode gelap, warna tema, jenis & ukuran font
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: ResponsiveBody(child: Text(s.settingsTitle))),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: [
            // Kartu pratinjau langsung
            _SectionLabel(s.previewLabel),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.adaptiveHero(context),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentColor(context).withValues(
                      alpha: isDark ? 0.22 : 0.28,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.totalBalance,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          theme.isEnglish ? 'English' : 'Indonesia',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(4250000),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${theme.isEnglish ? theme.preset.labelEn : theme.preset.labelId} • ${theme.font.label}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Bahasa
            _SectionLabel(s.languageLabel),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: _ChoicePill(
                        title: 'Bahasa Indonesia',
                        subtitle: 'id_ID',
                        selected: !theme.isEnglish,
                        onTap: () => theme.setLanguage('id'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoicePill(
                        title: 'English',
                        subtitle: 'en_US',
                        selected: theme.isEnglish,
                        onTap: () => theme.setLanguage('en'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Mode gelap
            _SectionLabel(s.darkMode),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                secondary: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    theme.isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: scheme.primary,
                  ),
                ),
                title: Text(
                  s.darkMode,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  theme.isDark
                      ? s.t('Tampilan gelap aktif', 'Dark appearance active')
                      : s.t('Tampilan terang aktif', 'Light appearance active'),
                ),
                value: theme.isDark,
                onChanged: theme.setDark,
              ),
            ),
            const SizedBox(height: 20),

            // Tema warna (5 preset)
            _SectionLabel(s.themeColorLabel),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final preset in AppColorPreset.values)
                      _ColorPresetCard(
                        preset: preset,
                        selected: preset == theme.preset,
                        isEnglish: theme.isEnglish,
                        onTap: () => theme.setColorPreset(preset),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Jenis huruf
            _SectionLabel(s.fontFamilyLabel),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < AppFontOption.values.length; i++) ...[
                    if (i > 0) const Divider(),
                    _FontTile(
                      font: AppFontOption.values[i],
                      selected: AppFontOption.values[i] == theme.font,
                      onTap: () => theme.setFont(AppFontOption.values[i]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Ukuran teks
            _SectionLabel(s.fontSizeLabel),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (var i = 0; i < AppFontScaleOption.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _ScalePill(
                          option: AppFontScaleOption.values[i],
                          selected:
                              AppFontScaleOption.values[i] == theme.fontScale,
                          isEnglish: theme.isEnglish,
                          onTap: () =>
                              theme.setFontScale(AppFontScaleOption.values[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            OutlinedButton.icon(
              onPressed: theme.resetAll,
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(s.resetDefault),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.mutedText(context),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? scheme.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          border: Border.all(
            color: selected ? scheme.primary : AppColors.cardBorder(context),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected ? scheme.primary : scheme.onSurface,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded,
                      size: 18, color: scheme.primary),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.mutedText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorPresetCard extends StatelessWidget {
  final AppColorPreset preset;
  final bool selected;
  final bool isEnglish;
  final VoidCallback onTap;

  const _ColorPresetCard({
    required this.preset,
    required this.selected,
    required this.isEnglish,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? preset.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          border: Border.all(
            color: selected ? preset.primary : AppColors.cardBorder(context),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [preset.deep, preset.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              isEnglish ? preset.labelEn : preset.labelId,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FontTile extends StatelessWidget {
  final AppFontOption font;
  final bool selected;
  final VoidCallback onTap;

  const _FontTile({
    required this.font,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      title: Text(
        font.label,
        style: AppTheme.previewStyle(
          font,
          TextStyle(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? scheme.primary : null,
          ),
        ),
      ),
      subtitle: Text(
        'Rp 1.250.000 • DompetKu',
        style: AppTheme.previewStyle(
          font,
          TextStyle(fontSize: 12, color: AppColors.mutedText(context)),
        ),
      ),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: scheme.primary)
          : const Icon(Icons.radio_button_unchecked_rounded),
    );
  }
}

class _ScalePill extends StatelessWidget {
  final AppFontScaleOption option;
  final bool selected;
  final bool isEnglish;
  final VoidCallback onTap;

  const _ScalePill({
    required this.option,
    required this.selected,
    required this.isEnglish,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected
              ? scheme.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          border: Border.all(
            color: selected ? scheme.primary : AppColors.cardBorder(context),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              'Aa',
              style: TextStyle(
                fontSize: 13 * option.scale,
                fontWeight: FontWeight.w800,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isEnglish ? option.labelEn : option.labelId,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? scheme.primary : AppColors.mutedText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

