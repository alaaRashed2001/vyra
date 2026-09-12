import 'package:flutter/material.dart';
import 'package:vyra/core/design_system/widgets/app_chip.dart';
import 'package:vyra/core/design_system/widgets/app_text_field.dart';

class ProductSearchField extends StatelessWidget {
  const ProductSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppSearchField(hint: 'Search the collection', onChanged: onChanged);
  }
}

class ProductCategoryChips extends StatelessWidget {
  const ProductCategoryChips({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppChipRow(
      labels: categories,
      selected: selectedCategory,
      onSelected: onSelected,
    );
  }
}
