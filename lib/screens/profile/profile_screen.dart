import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/statistics_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/input_dialog.dart';
import '../../widgets/responsive_body.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, ProfileProvider profile) async {
    final messenger = ScaffoldMessenger.of(context);
    final s = S.of(context);
    final name = await showInputDialog(
      context,
      title: s.t('Ubah nama', 'Edit name'),
      label: s.fullName,
      initialValue: profile.fullName,
      validator: validateNamaLengkap,
    );
    if (name == null) return;
    final ok = await profile.updateName(name);
    AppSnack.showOn(
      messenger,
      ok
          ? s.t('Nama diperbarui', 'Name updated')
          : (profile.actionError ?? s.t('Gagal menyimpan.', 'Failed to save.')),
      error: !ok,
    );
  }

  Future<void> _editBudget(BuildContext context, ProfileProvider profile) async {
    final messenger = ScaffoldMessenger.of(context);
    final s = S.of(context);
    final initial = profile.monthlyBudget > 0
        ? formatRupiah(profile.monthlyBudget).replaceAll(RegExp(r'[^0-9.]'), '')
        : '';
    final result = await showInputDialog(
      context,
      title: s.t('Batas anggaran bulanan', 'Monthly budget limit'),
      label: s.t('Nominal (0 untuk menonaktifkan)', 'Amount (0 to disable)'),
      initialValue: initial,
      keyboardType: TextInputType.number,
      prefixText: 'Rp ',
      inputFormatters: [RupiahInputFormatter()],
      validator: (v) => (v == null || v.trim().isEmpty)
          ? s.t('Nominal tidak boleh kosong', 'Amount cannot be empty')
          : null,
    );
    if (result == null) return;
    final ok = await profile.updateBudget(parseRupiahToDouble(result));
    AppSnack.showOn(
      messenger,
      ok
          ? s.t('Anggaran diperbarui', 'Budget updated')
          : (profile.actionError ?? s.t('Gagal menyimpan.', 'Failed to save.')),
      error: !ok,
    );
  }

  Future<void> _logout(BuildContext context) async {
    final s = S.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: s.t('Keluar dari akun?', 'Sign out?'),
      message: s.t(
        'Kamu harus masuk lagi untuk mengakses data.',
        'You will need to sign in again to access your data.',
      ),
      confirmLabel: s.t('Keluar', 'Sign out'),
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    final wallets = context.read<WalletProvider>();
    final categories = context.read<CategoryProvider>();
    final profile = context.read<ProfileProvider>();
    final tx = context.read<TransactionProvider>();
    final stats = context.read<StatisticsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final ok = await auth.signOut();
    if (ok) {
      wallets.reset();
      categories.reset();
      profile.reset();
      tx.reset();
      stats.reset();
    } else {
      AppSnack.showOn(
        messenger,
        auth.error ?? s.t('Gagal keluar.', 'Failed to sign out.'),
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseColor = AppColors.expenseColor(context);

    final name = profile.fullName.isEmpty
        ? s.t('Pengguna', 'User')
        : profile.fullName;
    final presetName =
        theme.isEnglish ? theme.preset.labelEn : theme.preset.labelId;
    final langName = theme.isEnglish ? 'English' : 'Indonesia';

    return Scaffold(
      appBar: AppBar(title: ResponsiveBody(child: Text(s.profileTitle))),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
          children: [
            // Kartu header profil bergradien dinamis
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.adaptiveHero(context),
                borderRadius: BorderRadius.circular(24),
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
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      name.characters.first.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          auth.email ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: s.t('Ubah nama', 'Edit name'),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _editName(context, profile),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _MenuLabel(s.accountBudget),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.person_outline_rounded,
                      color: scheme.primary,
                    ),
                    title: Text(
                      s.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(name),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _editName(context, profile),
                  ),
                  const Divider(),
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.flag_outlined,
                      color: AppColors.warningColor(context),
                    ),
                    title: Text(
                      s.t('Batas anggaran bulanan', 'Monthly budget limit'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      profile.monthlyBudget > 0
                          ? formatRupiah(profile.monthlyBudget)
                          : s.t('Belum diatur', 'Not set'),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _editBudget(context, profile),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _MenuLabel(s.settingsData),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.palette_outlined,
                      color: scheme.primary,
                    ),
                    title: Text(
                      s.appearanceLanguage,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('$langName • $presetName • ${theme.font.label}'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/pengaturan'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.account_balance_wallet_outlined,
                      color: scheme.primary,
                    ),
                    title: Text(
                      s.manageWallets,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(s.manageWalletsSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/dompet'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.category_outlined,
                      color: const Color(0xFF8B5CF6),
                    ),
                    title: Text(
                      s.manageCategories,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(s.manageCategoriesSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/kategori'),
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: _IconBox(
                      icon: Icons.dark_mode_outlined,
                      color: const Color(0xFF0EA5E9),
                    ),
                    title: Text(
                      s.darkMode,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      theme.isDark
                          ? s.t('Tampilan gelap aktif', 'Dark appearance active')
                          : s.t('Tampilan terang aktif', 'Light appearance active'),
                    ),
                    value: theme.isDark,
                    onChanged: theme.setDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                leading: _IconBox(
                  icon: Icons.logout_rounded,
                  color: expenseColor,
                ),
                title: Text(
                  s.logout,
                  style: TextStyle(
                    color: expenseColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => _logout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuLabel extends StatelessWidget {
  final String text;

  const _MenuLabel(this.text);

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

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBox({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
