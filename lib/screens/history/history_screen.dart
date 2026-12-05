import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_refresh.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/category.dart';
import '../../models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/load_state.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_header.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/month_year_picker.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/transaction_tile.dart';

/// Penanda header tanggal di daftar riwayat
class _DateGroup {
  final DateTime date;
  final double subtotal;

  const _DateGroup(this.date, this.subtotal);
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _scrollCtl = ScrollController();
  final _searchCtl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollCtl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollCtl.dispose();
    _searchCtl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtl.hasClients) return;
    final pos = _scrollCtl.position;
    if (pos.pixels >= pos.maxScrollExtent - 240) {
      context.read<TransactionProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceMs),
      () {
        if (!mounted) return;
        context.read<TransactionProvider>().setSearch(value);
      },
    );
  }

  Future<void> _pickMonth(TransactionProvider tx) async {
    final picked = await showMonthYearPicker(
      context,
      year: tx.filterYear,
      month: tx.filterMonth,
    );
    if (picked != null) {
      await tx.setMonth(picked.year, picked.month);
    }
  }

  Future<void> _pickCategory(TransactionProvider tx) async {
    final categories = context.read<CategoryProvider>().categories;
    final selected = await showModalBottomSheet<_CategoryChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _CategorySheet(
        categories: categories,
        selectedId: tx.filterCategoryId,
      ),
    );
    if (selected == null) return;
    await tx.setCategory(selected.category?.id, selected.category?.name);
  }

  void _resetFilter(TransactionProvider tx) {
    _searchCtl.clear();
    setState(() {});
    tx.resetFilter();
  }

  Future<bool> _confirmDelete() {
    return showConfirmDialog(
      context,
      title: 'Hapus transaksi?',
      message: 'Transaksi ini akan dihapus dan saldo dompet disesuaikan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
  }

  Future<void> _deleteTransaction(TransactionModel t) async {
    final tx = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final refresher = DataRefresher.of(context);
    final ok = await tx.delete(t.id);
    if (!mounted) return;
    unawaited(refresher.refreshAll());
    AppSnack.showOn(
      messenger,
      ok ? 'Transaksi dihapus' : (tx.actionError ?? 'Gagal menghapus.'),
      error: !ok,
    );
  }

  List<Object> _buildRows(List<TransactionModel> items) {
    final net = <DateTime, double>{};
    for (final t in items) {
      net[t.date] = (net[t.date] ?? 0) + (t.isIncome ? t.amount : -t.amount);
    }
    final rows = <Object>[];
    DateTime? current;
    for (final t in items) {
      if (current == null || current != t.date) {
        current = t.date;
        rows.add(_DateGroup(t.date, net[t.date] ?? 0));
      }
      rows.add(t);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.watch<TransactionProvider>();
    final rows = _buildRows(tx.items);
    final s = S.of(context);

    Widget list;
    if ((tx.historyState == LoadState.idle ||
            tx.historyState == LoadState.loading) &&
        tx.items.isEmpty) {
      list = const LoadingView(message: 'Memuat riwayat transaksi...');
    } else if (tx.historyState == LoadState.error && tx.items.isEmpty) {
      list = ErrorView(
        message: tx.historyError ?? 'Terjadi kesalahan.',
        onRetry: tx.loadHistory,
      );
    } else if (tx.items.isEmpty) {
      list = RefreshIndicator(
        onRefresh: tx.loadHistory,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 360,
              child: EmptyState(
                icon: tx.hasActiveFilter
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_outlined,
                title: tx.hasActiveFilter
                    ? 'Tidak ada hasil'
                    : 'Belum ada transaksi',
                message: tx.hasActiveFilter
                    ? 'Coba ubah atau reset filter pencarian.'
                    : 'Transaksi yang kamu catat akan muncul di sini.',
                actionLabel: tx.hasActiveFilter ? 'Reset filter' : null,
                onAction:
                    tx.hasActiveFilter ? () => _resetFilter(tx) : null,
              ),
            ),
          ],
        ),
      );
    } else {
      list = RefreshIndicator(
        onRefresh: tx.loadHistory,
        child: ListView.builder(
          controller: _scrollCtl,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == rows.length) {
              if (tx.loadingMore) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return const SizedBox(height: 8);
            }
            final row = rows[index];
            if (row is _DateGroup) {
              return DateHeader(date: row.date, subtotal: row.subtotal);
            }
            final t = row as TransactionModel;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(t.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(),
                onDismissed: (_) => _deleteTransaction(t),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: AppColors.expenseColor(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hapus',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.delete_outline_rounded, color: Colors.white),
                    ],
                  ),
                ),
                child: TransactionTile(
                  transaction: t,
                  onTap: () => context.push('/transaksi/ubah', extra: t),
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: ResponsiveBody(child: Text(s.historyTitle)),
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                controller: _searchCtl,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: s.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtl.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtl.clear();
                            _debounce?.cancel();
                            tx.setSearch('');
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
            _FilterBar(
              tx: tx,
              onPickMonth: () => _pickMonth(tx),
              onPickCategory: () => _pickCategory(tx),
              onReset: () => _resetFilter(tx),
            ),
            Expanded(child: list),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final TransactionProvider tx;
  final VoidCallback onPickMonth;
  final VoidCallback onPickCategory;
  final VoidCallback onReset;

  const _FilterBar({
    required this.tx,
    required this.onPickMonth,
    required this.onPickCategory,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final monthLabel = formatBulanTahun(DateTime(tx.filterYear, tx.filterMonth));
    final typeLabel = tx.filterType == AppConstants.typeIncome
        ? s.incomeShort
        : tx.filterType == AppConstants.typeExpense
            ? s.expenseShort
            : null;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.calendar_month_rounded, size: 17),
                label: Text(monthLabel),
                onPressed: onPickMonth,
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(s.all),
                selected: tx.filterType == null,
                onSelected: (_) => tx.setType(null),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(s.incomeShort),
                selected: tx.filterType == AppConstants.typeIncome,
                onSelected: (_) => tx.setType(AppConstants.typeIncome),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(s.expenseShort),
                selected: tx.filterType == AppConstants.typeExpense,
                onSelected: (_) => tx.setType(AppConstants.typeExpense),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.category_outlined, size: 17),
                label: Text(s.category),
                onPressed: onPickCategory,
              ),
              if (tx.hasActiveFilter) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                  label: Text(s.reset),
                ),
              ],
            ],
          ),
        ),
        if (typeLabel != null ||
            tx.filterCategoryId != null ||
            tx.search.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (typeLabel != null)
                    InputChip(
                      label: Text('Tipe: $typeLabel'),
                      onDeleted: () => tx.setType(null),
                    ),
                  if (tx.filterCategoryId != null)
                    InputChip(
                      label: Text('Kategori: ${tx.filterCategoryName ?? ''}'),
                      onDeleted: () => tx.setCategory(null, null),
                    ),
                  if (tx.search.isNotEmpty)
                    InputChip(
                      label: Text('Cari: ${tx.search}'),
                      onDeleted: () => tx.setSearch(''),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _CategoryChoice {
  final Category? category;

  const _CategoryChoice(this.category);
}

class _CategorySheet extends StatelessWidget {
  final List<Category> categories;
  final String? selectedId;

  const _CategorySheet({required this.categories, required this.selectedId});

  @override
  Widget build(BuildContext context) {
    final income =
        categories.where((c) => c.type == AppConstants.typeIncome).toList();
    final expense =
        categories.where((c) => c.type == AppConstants.typeExpense).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            'Pilih Kategori',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.all_inclusive_rounded),
            title: const Text('Semua kategori'),
            trailing: selectedId == null ? const Icon(Icons.check_rounded) : null,
            onTap: () => Navigator.of(context).pop(const _CategoryChoice(null)),
          ),
          _section(context, 'Pengeluaran', expense),
          _section(context, 'Pemasukan', income),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Category> list) {
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final c in list)
              ChoiceChip(
                avatar: CircleAvatar(
                  radius: 6,
                  backgroundColor: colorFromHex(c.colorHex),
                ),
                label: Text(c.name),
                selected: c.id == selectedId,
                onSelected: (_) =>
                    Navigator.of(context).pop(_CategoryChoice(c)),
              ),
          ],
        ),
      ],
    );
  }
}
