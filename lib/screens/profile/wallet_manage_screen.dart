import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/icon_map.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_refresh.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/wallet.dart';
import '../../providers/load_state.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/responsive_body.dart';

class _WalletForm {
  final String name;
  final String iconName;

  const _WalletForm(this.name, this.iconName);
}

class WalletManageScreen extends StatelessWidget {
  const WalletManageScreen({super.key});

  Future<void> _openForm(BuildContext context, {Wallet? wallet}) async {
    final provider = context.read<WalletProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<_WalletForm>(
      context: context,
      builder: (_) => _WalletDialog(wallet: wallet),
    );
    if (result == null) return;

    final ok = wallet == null
        ? await provider.add(name: result.name, iconName: result.iconName)
        : await provider.update(
            id: wallet.id,
            name: result.name,
            iconName: result.iconName,
          );
    AppSnack.showOn(
      messenger,
      ok
          ? (wallet == null ? 'Dompet ditambahkan' : 'Dompet diperbarui')
          : (provider.actionError ?? 'Gagal menyimpan dompet.'),
      error: !ok,
    );
  }

  Future<void> _delete(BuildContext context, Wallet wallet) async {
    final provider = context.read<WalletProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (provider.wallets.length <= 1) {
      AppSnack.show(
        context,
        'Dompet terakhir tidak dapat dihapus.',
        error: true,
      );
      return;
    }

    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus dompet "${wallet.name}"?',
      message:
          'Semua transaksi di dompet ini ikut terhapus dan tidak dapat dikembalikan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final refresher = DataRefresher.of(context);
    final ok = await provider.delete(wallet.id);
    if (ok) unawaited(refresher.refreshAll());
    AppSnack.showOn(
      messenger,
      ok ? 'Dompet dihapus' : (provider.actionError ?? 'Gagal menghapus.'),
      error: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WalletProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget body;
    if (provider.state == LoadState.loading && provider.wallets.isEmpty) {
      body = const LoadingView(message: 'Memuat daftar dompet...');
    } else if (provider.state == LoadState.error && provider.wallets.isEmpty) {
      body = ErrorView(
        message: provider.error ?? 'Terjadi kesalahan.',
        onRetry: provider.load,
      );
    } else if (provider.wallets.isEmpty) {
      body = EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Belum ada dompet',
        message: 'Tambahkan dompet untuk mulai mencatat transaksi.',
        actionLabel: 'Tambah dompet',
        onAction: () => _openForm(context),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: provider.load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          itemCount: provider.wallets.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final w = provider.wallets[i];
            return Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(getIconData(w.iconName), color: scheme.primary),
                ),
                title: Text(
                  w.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  formatRupiah(w.balance),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: w.balance < 0
                        ? AppColors.expenseColor(context)
                        : (isDark
                            ? AppColors.darkMutedText
                            : AppColors.lightMutedText),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Ubah dompet',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openForm(context, wallet: w),
                    ),
                    IconButton(
                      tooltip: 'Hapus dompet',
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.expenseColor(context),
                      ),
                      onPressed: () => _delete(context, w),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const ResponsiveBody(child: Text('Kelola Dompet'))),
      body: ResponsiveBody(child: body),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.emerald,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah dompet'),
      ),
    );
  }
}

class _WalletDialog extends StatefulWidget {
  final Wallet? wallet;

  const _WalletDialog({this.wallet});

  @override
  State<_WalletDialog> createState() => _WalletDialogState();
}

class _WalletDialogState extends State<_WalletDialog> {
  late final TextEditingController _nameCtl =
      TextEditingController(text: widget.wallet?.name ?? '');
  final _formKey = GlobalKey<FormState>();
  late String _icon = widget.wallet?.iconName ?? walletIconKeys.first;

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_WalletForm(_nameCtl.text.trim(), _icon));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.wallet == null ? 'Tambah dompet' : 'Ubah dompet'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameCtl,
              autofocus: true,
              maxLength: 30,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama dompet'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama dompet tidak boleh kosong'
                  : null,
            ),
            const SizedBox(height: 8),
            const Text('Pilih ikon', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in walletIconKeys)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _icon = key),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: key == _icon
                            ? scheme.primary.withValues(alpha: 0.14)
                            : null,
                        border: Border.all(
                          color: key == _icon
                              ? scheme.primary
                              : AppColors.cardBorder(context),
                          width: key == _icon ? 2 : 1,
                        ),
                      ),
                      child: Icon(
                        getIconData(key),
                        color: key == _icon ? scheme.primary : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
