import 'package:flutter/material.dart';
import 'package:romeu_lanches_mobile/core/theme/brand.dart';
import 'package:romeu_lanches_mobile/features/catalog/data/catalog_controller.dart';
import 'package:signals_flutter/signals_flutter.dart';

class CategoryChips extends SignalWidget {
  final CatalogController catalog;
  final void Function(String id)? onSelected;
  final bool showSelectedBackground;

  const CategoryChips({
    super.key,
    required this.catalog,
    this.onSelected,
    this.showSelectedBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final categories = catalog.categories.value;
    final selected = catalog.selectedCategoryId.value;

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category.id == selected;

          final active = showSelectedBackground && isSelected;
          // Selecionada: o gradiente da marca; as outras, brancas com borda.
          return GestureDetector(
            onTap: () {
              catalog.selectCategory(category.id);
              onSelected?.call(category.id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: active ? Brand.gradient : null,
                color: active ? null : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active ? Colors.transparent : const Color(0xFFF0DFCB),
                ),
                boxShadow: active
                    ? const [
                        BoxShadow(
                          color: Color(0x40E5361A),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                category.name,
                style: TextStyle(
                  color: active ? Colors.white : Brand.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
