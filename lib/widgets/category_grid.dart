import 'package:flutter/material.dart';

import '../core/constants/icon_map.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/color_utils.dart';
import '../models/category.dart';

/// Grid kategori berikon modern (4 kolom) untuk memilih kategori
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = AppColors.cardBorder(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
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
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSelected(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: selected
                    ? color.withValues(alpha: isDark ? 0.22 : 0.13)
                    : (isDark
                        ? AppColors.darkSurface
                        : AppColors.lightSurface),
                border: Border.all(
                  color: selected ? color : borderColor,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(getIconData(cat.iconName), color: color, size: 20),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      height: 1.15,
                    ),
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
