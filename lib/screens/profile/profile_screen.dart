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

    final name = profile.fullName.isEmpty ? 'Pengguna' : profile.fullName;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      name.characters.first.toUpperCase(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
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
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          auth.email ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Nama lengkap'),
                  subtitle: Text(name),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editName(context, profile),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Batas anggaran bulanan'),
                  subtitle: Text(
                    profile.monthlyBudget > 0
                        ? formatRupiah(profile.monthlyBudget)
                        : 'Belum diatur',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editBudget(context, profile),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('Kelola dompet'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/dompet'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Kelola kategori'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/kategori'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode gelap'),
                  value: theme.isDark,
                  onChanged: theme.setDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.expense),
              title: const Text(
                'Keluar',
                style: TextStyle(color: AppColors.expense),
              ),
              onTap: () => _logout(context),
            ),
          ),
        ],
      ),
    );
  }
}
