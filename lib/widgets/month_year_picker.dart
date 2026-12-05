import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';

/// Pemilih bulan & tahun. Mengembalikan `DateTime(tahun, bulan)` atau null.
Future<DateTime?> showMonthYearPicker(
  BuildContext context, {
  required int year,
  required int month,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (ctx) => _MonthYearDialog(year: year, month: month),
  );
}

class _MonthYearDialog extends StatefulWidget {
  final int year;
  final int month;

  const _MonthYearDialog({required this.year, required this.month});

  @override
  State<_MonthYearDialog> createState() => _MonthYearDialogState();
}

class _MonthYearDialogState extends State<_MonthYearDialog> {
  late int _year = widget.year;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Tahun sebelumnya',
            onPressed: () => setState(() => _year--),
            icon: const Icon(Icons.chevron_left),
          ),
          Text('$_year'),
          IconButton(
            tooltip: 'Tahun berikutnya',
            onPressed: () => setState(() => _year++),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      content: SizedBox(
        width: 300,
        child: GridView.count(
          shrinkWrap: true,
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.8,
          children: [
            for (var m = 1; m <= 12; m++)
              _MonthButton(
                label: formatBulanSingkat(m),
                selected: _year == widget.year && m == widget.month,
                onTap: () => Navigator.of(context).pop(DateTime(_year, m)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
      ],
    );
  }
}

class _MonthButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MonthButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? scheme.onPrimary : scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

