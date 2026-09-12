import 'package:flutter/material.dart';

class CategoryVisuals {
  CategoryVisuals._();

  static IconData iconFor(String category) {
    final key = category.toLowerCase();
    if (key.contains('electr')) return Icons.headphones_outlined;
    if (key.contains('jewel')) return Icons.diamond_outlined;
    if (key.contains('women')) return Icons.checkroom_outlined;
    if (key.contains('men')) return Icons.watch_outlined;
    return Icons.grid_view_outlined;
  }
}
