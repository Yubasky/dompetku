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

/// Form satu layar untuk Tambah & Edit transaksi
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
    // Saat edit, kembalikan efek transaksi lama pada dompet yang sama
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

    // Pastikan dompet terpilih valid
    if (wallets.wallets.isNotEmpty &&
        (_walletId == null || wallets.findById(_walletId!) == null)) {
      _walletId = wallets.wallets.first.id;
    }
    final typeCategories = categories.byType(_type);
    final warning = _balanceWarning(wallets);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Transaksi' : 'Tambah Transaksi'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus transaksi',
              onPressed: saving ? null : _delete,
              icon: Icon(Icons.delete_outline, color: scheme.error),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: AppConstants.typeIncome,
                    label: Text('Pemasukan'),
                    icon: Icon(Icons.arrow_downward_rounded),
                  ),
                  ButtonSegment(
                    value: AppConstants.typeExpense,
                    label: Text('Pengeluaran'),
                    icon: Icon(Icons.arrow_upward_rounded),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) => setState(() {
                  _type = selection.first;
                  _categoryId = null;
                  _categoryError = false;
                }),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountCtl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                validator: validateNominal,
                onChanged: (_) => setState(() {}),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _type == AppConstants.typeIncome
                      ? AppColors.income
                      : AppColors.expense,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                ),
              ),
              if (warning != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 18, color: AppColors.warning),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          warning,
                          style: const TextStyle(color: AppColors.warning),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                'Kategori',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (typeCategories.isEmpty)
                const Text('Memuat kategori...')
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
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Pilih salah satu kategori',
                    style: TextStyle(color: scheme.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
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
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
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
                  validator: (v) => v == null ? 'Dompet wajib dipilih' : null,
                ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: Icon(Icons.event_outlined),
                  ),
                  child: Text(formatTanggalLengkap(_date)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteCtl,
                maxLength: AppConstants.maxNoteLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: saving ? null : _submit,
                child: saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
