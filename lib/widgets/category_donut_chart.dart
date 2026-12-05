import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/utils/color_utils.dart';
import '../core/utils/formatters.dart';
import '../models/monthly_summary.dart';

/// Donut chart pengeluaran per kategori + legenda (nominal & persentase)
class CategoryDonutChart extends StatefulWidget {
  final List<CategoryTotal> data;

  const CategoryDonutChart({super.key, required this.data});

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int _touched = -1;

  @override
  void didUpdateWidget(covariant CategoryDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_touched >= widget.data.length) _touched = -1;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final total = data.fold(0.0, (sum, c) => sum + c.total);
    final selected = (_touched >= 0 && _touched < data.length)
        ? data[_touched]
        : null;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 70,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      final index =
                          response?.touchedSection?.touchedSectionIndex ?? -1;
                      if (!event.isInterestedForInteractions) return;
                      setState(() => _touched = index);
                    },
                  ),
                  sections: [
                    for (var i = 0; i < data.length; i++)
                      PieChartSectionData(
                        value: data[i].total,
                        color: colorFromHex(data[i].colorHex),
                        radius: i == _touched ? 38 : 30,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selected?.name ?? 'Total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatRupiah(selected?.total ?? total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (selected != null && total > 0)
                      Text(
                        '${(selected.total / total * 100).toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < data.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(() => _touched = _touched == i ? -1 : i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colorFromHex(data[i].colorHex),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      data[i].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight:
                            i == _touched ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(formatRupiah(data[i].total)),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 52,
                    child: Text(
                      total > 0
                          ? '${(data[i].total / total * 100).toStringAsFixed(1)}%'
                          : '0%',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

