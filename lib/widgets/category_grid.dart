import 'package:flutter/material.dart';

import '../core/constants/icon_map.dart';
import '../core/utils/color_utils.dart';
import '../models/category.dart';

/// Grid kategori berikon (4 kolom) untuk memilih kategori
class CategoryGrid extends StatelessWidget {
  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<Category> onSelected;

  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final cat = categories[index];
        final color = colorFromHex(cat.colorHex);
        final selected = cat.id == selectedId;
        return Semantics(
          button: true,
          selected: selected,
          label: 'Kategori ${cat.name}',
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onSelected(cat),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: selected ? color.withValues(alpha: 0.15) : null,
                border: Border.all(
                  color: selected ? color : scheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(getIconData(cat.iconName), color: color),
                  const SizedBox(height: 4),
                  Text(
                    cat.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
