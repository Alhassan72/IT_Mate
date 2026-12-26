import 'package:flutter/material.dart';

class SortOption<T> {
  const SortOption({required this.value, required this.label});
  final T value;
  final String label;
}

abstract final class AppSortSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required T current,
    required List<SortOption<T>> options,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final opt in options)
              ListTile(
                title: Text(opt.label),
                trailing: current == opt.value ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, opt.value),
              ),
          ],
        ),
      ),
    );
  }
}
