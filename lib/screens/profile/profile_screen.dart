import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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
    final name = await showInputDialog(
      context,
      title: 'Ubah nama',
      label: 'Nama lengkap',
      initialValue: profile.fullName,
      validator: validateNamaLengkap,
    );
    if (name == null) return;
    final ok = await profile.updateName(name);
    AppSnack.showOn(
      messenger,
      ok ? 'Nama diperbarui' : (profile.actionError ?? 'Gagal menyimpan.'),
      error: !ok,
    );
  }

  Future<void> _editBudget(BuildContext context, ProfileProvider profile) async {
    final messenger = ScaffoldMessenger.of(context);
    final initial = profile.monthlyBudget > 0
        ? formatRupiah(profile.monthlyBudget).replaceAll(RegExp(r'[^0-9.]'), '')
        : '';
    final result = await showInputDialog(
      context,
      title: 'Batas anggaran bulanan',
      label: 'Nominal (0 untuk menonaktifkan)',
      initialValue: initial,
      keyboardType: TextInputType.number,
      prefixText: 'Rp ',
      inputFormatters: [RupiahInputFormatter()],
      validator: (v) => (v == null || v.trim().isEmpty)
          ? 'Nominal tidak boleh kosong'
          : null,
    );
    if (result == null) return;
    final ok = await profile.updateBudget(parseRupiahToDouble(result));
    AppSnack.showOn(
      messenger,
      ok ? 'Anggaran diperbarui' : (profile.actionError ?? 'Gagal menyimpan.'),
      error: !ok,
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Kamu harus masuk lagi untuk mengakses data.',
      confirmLabel: 'Keluar',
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
      AppSnack.showOn(messenger, auth.error ?? 'Gagal keluar.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseColor = AppColors.expenseColor(context);

    final name = profile.fullName.isEmpty ? 'Pengguna' : profile.fullName;

    return Scaffold(
      appBar: AppBar(title: const ResponsiveBody(child: Text('Profil'))),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
          children: [
            // Kartu header profil bergradien emerald
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.adaptiveHero(context),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emerald.withValues(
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
                    tooltip: 'Ubah nama',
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
            _MenuLabel('Akun & Anggaran'),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.person_outline_rounded,
                      color: scheme.primary,
                    ),
                    title: const Text(
                      'Nama lengkap',
                      style: TextStyle(fontWeight: FontWeight.w600),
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
                    title: const Text(
                      'Batas anggaran bulanan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      profile.monthlyBudget > 0
                          ? formatRupiah(profile.monthlyBudget)
                          : 'Belum diatur',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _editBudget(context, profile),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _MenuLabel('Pengaturan & Data'),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.account_balance_wallet_outlined,
                      color: scheme.primary,
                    ),
                    title: const Text(
                      'Kelola dompet',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('Tambah, ubah nama, atau atur ikon'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/dompet'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: _IconBox(
                      icon: Icons.category_outlined,
                      color: const Color(0xFF8B5CF6),
                    ),
                    title: const Text(
                      'Kelola kategori',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('Buat kategori kustom sesuai kebutuhan'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/kategori'),
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: _IconBox(
                      icon: Icons.dark_mode_outlined,
                      color: const Color(0xFF0EA5E9),
                    ),
                    title: const Text(
                      'Mode gelap',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      theme.isDark ? 'Tampilan gelap aktif' : 'Tampilan terang aktif',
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
                  'Keluar dari akun',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: isDark ? AppColors.darkMutedText : AppColors.lightMutedText,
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
