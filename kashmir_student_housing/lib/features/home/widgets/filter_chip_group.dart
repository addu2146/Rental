import 'package:flutter/material.dart';

class FilterChipGroup<T> extends StatelessWidget {
  const FilterChipGroup({
    super.key,
    required this.items,
    required this.value,
    required this.onSelected,
    required this.label,
  });

  final List<T> items;
  final T? value;
  final ValueChanged<T?> onSelected;
  final String Function(T item) label;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: items
          .map(
            (item) => ChoiceChip(
              label: Text(label(item)),
              selected: item == value,
              onSelected: (_) => onSelected(item == value ? null : item),
            ),
          )
          .toList(),
    );
  }
}
