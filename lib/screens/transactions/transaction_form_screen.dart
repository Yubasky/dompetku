import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_refresh.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/validators.dart';
import '../../models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/category_grid.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/responsive_body.dart';

/// Form satu layar modern untuk Tambah & Edit transaksi
class TransactionFormScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const TransactionFormScreen({super.key, this.transaction});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtl = TextEditingController();
  final _noteCtl = TextEditingController();

  late String _type;
  late DateTime _date;
  String? _categoryId;
  String? _walletId;
  bool _categoryError = false;

  bool get _isEdit => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    if (t != null) {
      _type = t.type;
      _date = t.date;
      _categoryId = t.categoryId;
      _walletId = t.walletId;
      _amountCtl.text = NumberFormat('#,###', 'id_ID').format(t.amount.round());
      _noteCtl.text = t.note;
    } else {
      _type = AppConstants.typeExpense;
      final now = DateTime.now();
      _date = DateTime(now.year, now.month, now.day);
    }
  }

  @override
  void dispose() {
    _amountCtl.dispose();
    _noteCtl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Peringatan (bukan blokir) bila pengeluaran melebihi saldo dompet
  String? _balanceWarning(WalletProvider wallets) {
    if (_type != AppConstants.typeExpense || _walletId == null) return null;
    final wallet = wallets.findById(_walletId!);
    if (wallet == null) return null;
    final amount = parseRupiahToDouble(_amountCtl.text);
    if (amount <= 0) return null;

    var available = wallet.balance;
    final old = widget.transaction;
    if (old != null && old.walletId == wallet.id) {
      available += old.isIncome ? -old.amount : old.amount;
    }
    if (amount > available) {
      return 'Pengeluaran melebihi saldo dompet (${formatRupiah(available)}).';
    }
    return null;
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    if (_categoryId == null) {
      setState(() => _categoryError = true);
      return;
    }
    if (!valid || _walletId == null) return;

    final provider = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final refresher = DataRefresher.of(context);

    final ok = await provider.save(
      id: widget.transaction?.id,
      walletId: _walletId!,
      categoryId: _categoryId!,
      type: _type,
      amount: parseRupiahToDouble(_amountCtl.text),
      note: _noteCtl.text.trim(),
      date: _date,
    );
    if (!mounted) return;

    if (ok) {
      unawaited(refresher.refreshAll());
      AppSnack.showOn(
        messenger,
        _isEdit ? 'Transaksi diperbarui' : 'Transaksi disimpan',
      );
      navigator.pop();
    } else {
      AppSnack.showOn(
        messenger,
        provider.actionError ?? 'Gagal menyimpan transaksi.',
        error: true,
      );
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus transaksi?',
      message: 'Transaksi ini akan dihapus dan saldo dompet disesuaikan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final refresher = DataRefresher.of(context);

    final ok = await provider.delete(widget.transaction!.id);
    if (!mounted) return;

    unawaited(refresher.refreshAll());
    if (ok) {
      AppSnack.showOn(messenger, 'Transaksi dihapus');
      navigator.pop();
    } else {
      AppSnack.showOn(
        messenger,
        provider.actionError ?? 'Gagal menghapus transaksi.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallets = context.watch<WalletProvider>();
    final categories = context.watch<CategoryProvider>();
    final saving = context.select<TransactionProvider, bool>((p) => p.saving);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (wallets.wallets.isNotEmpty &&
        (_walletId == null || wallets.findById(_walletId!) == null)) {
      _walletId = wallets.wallets.first.id;
    }
    final typeCategories = categories.byType(_type);
    final warning = _balanceWarning(wallets);
    final isIncome = _type == AppConstants.typeIncome;
    final accentColor = isIncome
        ? AppColors.incomeColor(context)
        : AppColors.expenseColor(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Transaksi' : 'Tambah Transaksi'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus transaksi',
              onPressed: saving ? null : _delete,
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveBody(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // Toggle Tipe Transaksi
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface
                        : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.cardBorder(context)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TypeTab(
                          label: 'Pengeluaran',
                          icon: Icons.north_east_rounded,
                          selected: !isIncome,
                          activeColor: AppColors.expenseColor(context),
                          onTap: () => setState(() {
                            _type = AppConstants.typeExpense;
                            _categoryId = null;
                            _categoryError = false;
                          }),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _TypeTab(
                          label: 'Pemasukan',
                          icon: Icons.south_west_rounded,
                          selected: isIncome,
                          activeColor: AppColors.incomeColor(context),
                          onTap: () => setState(() {
                            _type = AppConstants.typeIncome;
                            _categoryId = null;
                            _categoryError = false;
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Kartu input nominal besar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nominal',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkMutedText
                                : AppColors.lightMutedText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _amountCtl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [RupiahInputFormatter()],
                          validator: validateNominal,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            prefixText: 'Rp ',
                            prefixStyle: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: accentColor.withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                        if (warning != null)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warningColor(context)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                  color: AppColors.warningColor(context),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    warning,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warningColor(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  'Pilih Kategori',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                if (typeCategories.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Memuat kategori...'),
                  )
                else
                  CategoryGrid(
                    categories: typeCategories,
                    selectedId: _categoryId,
                    onSelected: (c) => setState(() {
                      _categoryId = c.id;
                      _categoryError = false;
                    }),
                  ),
                if (_categoryError)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Pilih salah satu kategori',
                      style: TextStyle(color: scheme.error, fontSize: 12.5),
                    ),
                  ),
                const SizedBox(height: 18),

                // Detail dompet, tanggal, catatan dalam kartu
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        if (wallets.wallets.isEmpty)
                          const Text(
                            'Belum ada dompet. Tambahkan dompet dulu di menu Profil.',
                          )
                        else
                          DropdownButtonFormField<String>(
                            initialValue: _walletId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Dompet',
                              prefixIcon:
                                  Icon(Icons.account_balance_wallet_outlined),
                            ),
                            items: [
                              for (final w in wallets.wallets)
                                DropdownMenuItem(
                                  value: w.id,
                                  child: Text(
                                    '${w.name} • ${formatRupiah(w.balance)}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() => _walletId = v),
                            validator: (v) =>
                                v == null ? 'Dompet wajib dipilih' : null,
                          ),
                        const SizedBox(height: 14),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Tanggal',
                              prefixIcon: Icon(Icons.event_outlined),
                              suffixIcon: Icon(Icons.chevron_right_rounded),
                            ),
                            child: Text(formatTanggalLengkap(_date)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _noteCtl,
                          maxLength: AppConstants.maxNoteLength,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Catatan (opsional)',
                            hintText: 'Contoh: Makan siang bersama teman',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: saving ? null : _submit,
                  child: saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Transaksi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = selected
        ? activeColor
        : (isDark ? AppColors.darkMutedText : AppColors.lightMutedText);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 46,
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: isDark ? 0.22 : 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
