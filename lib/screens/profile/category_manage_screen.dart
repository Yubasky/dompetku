import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/icon_map.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/color_utils.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/category.dart';
import '../../providers/category_provider.dart';
import '../../providers/load_state.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/responsive_body.dart';

class _CategoryForm {
  final String name;
  final String type;
  final String iconName;
  final String colorHex;

  const _CategoryForm(this.name, this.type, this.iconName, this.colorHex);
}

class CategoryManageScreen extends StatelessWidget {
  const CategoryManageScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    Category? category,
    String? initialType,
  }) async {
    final provider = context.read<CategoryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<_CategoryForm>(
      context: context,
      builder: (_) => _CategoryDialog(
        category: category,
        initialType: initialType ?? AppConstants.typeExpense,
      ),
    );
    if (result == null) return;

    final ok = category == null
        ? await provider.add(
            name: result.name,
            type: result.type,
            iconName: result.iconName,
            colorHex: result.colorHex,
          )
        : await provider.update(
            id: category.id,
            name: result.name,
            iconName: result.iconName,
            colorHex: result.colorHex,
          );
    AppSnack.showOn(
      messenger,
      ok
          ? (category == null ? 'Kategori ditambahkan' : 'Kategori diperbarui')
          : (provider.actionError ?? 'Gagal menyimpan kategori.'),
      error: !ok,
    );
  }

  Future<void> _delete(BuildContext context, Category category) async {
    final provider = context.read<CategoryProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus kategori "${category.name}"?',
      message: 'Kategori yang sudah dipakai transaksi tidak dapat dihapus.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!confirmed) return;

    final ok = await provider.delete(category.id);
    AppSnack.showOn(
      messenger,
      ok ? 'Kategori dihapus' : (provider.actionError ?? 'Gagal menghapus.'),
      error: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();

    Widget body;
    if (provider.state == LoadState.loading && provider.categories.isEmpty) {
      body = const LoadingView(message: 'Memuat kategori...');
    } else if (provider.state == LoadState.error &&
        provider.categories.isEmpty) {
      body = ErrorView(
        message: provider.error ?? 'Terjadi kesalahan.',
        onRetry: provider.load,
      );
    } else {
      body = TabBarView(
        children: [
          _CategoryList(
            type: AppConstants.typeExpense,
            onEdit: (c) => _openForm(context, category: c),
            onDelete: (c) => _delete(context, c),
          ),
          _CategoryList(
            type: AppConstants.typeIncome,
            onEdit: (c) => _openForm(context, category: c),
            onDelete: (c) => _delete(context, c),
          ),
        ],
      );
    }

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (tabContext) => Scaffold(
          appBar: AppBar(
            title: const ResponsiveBody(child: Text('Kelola Kategori')),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Pengeluaran'),
                Tab(text: 'Pemasukan'),
              ],
            ),
          ),
          body: ResponsiveBody(child: body),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.emerald,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onPressed: () {
              final index = DefaultTabController.of(tabContext).index;
              _openForm(
                context,
                initialType: index == 0
                    ? AppConstants.typeExpense
                    : AppConstants.typeIncome,
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah kategori'),
          ),
        ),
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final String type;
  final ValueChanged<Category> onEdit;
  final ValueChanged<Category> onDelete;

  const _CategoryList({
    required this.type,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();
    final all = provider.byType(type);
    final mine = all.where((c) => !c.isSystem).toList();
    final system = all.where((c) => c.isSystem).toList();

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
        children: [
          Text(
            'Kategori saya',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (mine.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Belum ada kategori kustom. Ketuk "Tambah kategori" di bawah.',
                ),
              ),
            )
          else
            for (final c in mine)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CategoryTile(
                  category: c,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Ubah kategori',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => onEdit(c),
                      ),
                      IconButton(
                        tooltip: 'Hapus kategori',
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.expenseColor(context),
                        ),
                        onPressed: () => onDelete(c),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 16),
          Text(
            'Kategori bawaan (hanya baca)',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final c in system)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CategoryTile(
                category: c,
                trailing: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.lock_outline_rounded, size: 20),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final Widget trailing;

  const _CategoryTile({required this.category, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = colorFromHex(category.colorHex);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.20 : 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(getIconData(category.iconName), color: color),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: trailing,
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  final Category? category;
  final String initialType;

  const _CategoryDialog({this.category, required this.initialType});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final TextEditingController _nameCtl =
      TextEditingController(text: widget.category?.name ?? '');
  final _formKey = GlobalKey<FormState>();
  late String _type = widget.category?.type ?? widget.initialType;
  late String _icon = widget.category?.iconName ?? categoryIconKeys.first;
  late String _color = widget.category?.colorHex ?? categoryColorPalette.first;

  bool get _isEdit => widget.category != null;

  @override
  void dispose() {
    _nameCtl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(
        _CategoryForm(_nameCtl.text.trim(), _type, _icon, _color),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(_isEdit ? 'Ubah kategori' : 'Tambah kategori'),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_isEdit) ...[
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: AppConstants.typeExpense,
                        label: Text('Pengeluaran'),
                      ),
                      ButtonSegment(
                        value: AppConstants.typeIncome,
                        label: Text('Pemasukan'),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _nameCtl,
                  autofocus: true,
                  maxLength: 25,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama kategori'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama kategori tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 8),
                const Text('Ikon', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final key in categoryIconKeys)
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _icon = key),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: key == _icon
                                ? colorFromHex(_color).withValues(alpha: 0.18)
                                : null,
                            border: Border.all(
                              color: key == _icon
                                  ? colorFromHex(_color)
                                  : AppColors.cardBorder(context),
                              width: key == _icon ? 2 : 1,
                            ),
                          ),
                          child: Icon(
                            getIconData(key),
                            color: key == _icon ? colorFromHex(_color) : null,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Warna', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final hex in categoryColorPalette)
                      Semantics(
                        button: true,
                        label: 'Warna $hex',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => setState(() => _color = hex),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colorFromHex(hex),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: hex == _color
                                    ? scheme.onSurface
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: hex == _color
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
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
