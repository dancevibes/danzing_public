import 'package:flutter/material.dart';

import '../dz_design_system.dart';

enum GlobalListSort { alphabetical, earliest, latest }

extension GlobalListSortLabel on GlobalListSort {
  String get label {
    switch (this) {
      case GlobalListSort.alphabetical:
        return 'Alphabetical (A-Z)';
      case GlobalListSort.earliest:
        return 'Earliest to latest';
      case GlobalListSort.latest:
        return 'Latest to earliest';
    }
  }
}

List<T> filterAndSortList<T>({
  required Iterable<T> items,
  required String query,
  required String Function(T item) searchableText,
  required DateTime? Function(T item) date,
  GlobalListSort sort = GlobalListSort.latest,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  final filtered = items
      .where(
        (item) =>
            normalizedQuery.isEmpty ||
            searchableText(item).toLowerCase().contains(normalizedQuery),
      )
      .toList();

  filtered.sort((a, b) {
    if (sort == GlobalListSort.alphabetical) {
      final comparison = searchableText(
        a,
      ).trim().toLowerCase().compareTo(searchableText(b).trim().toLowerCase());
      return comparison != 0 ? comparison : 0;
    }

    final aDate = date(a);
    final bDate = date(b);
    if (aDate == null && bDate == null) return 0;
    if (aDate == null) return 1;
    if (bDate == null) return -1;
    final comparison = aDate.compareTo(bDate);
    return sort == GlobalListSort.earliest ? comparison : -comparison;
  });
  return filtered;
}

class GlobalListControls extends StatelessWidget {
  const GlobalListControls({
    super.key,
    required this.controller,
    required this.sort,
    required this.onQueryChanged,
    required this.onSortChanged,
    this.hintText = 'Search items...',
    this.showSort = true,
  });

  final TextEditingController controller;
  final GlobalListSort sort;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<GlobalListSort> onSortChanged;
  final String hintText;
  final bool showSort;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DzSearchField(
          controller: controller,
          onChanged: onQueryChanged,
          hintText: hintText,
        ),
        if (showSort) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<GlobalListSort>(
            value: sort,
            isDense: true,
            decoration: const InputDecoration(
              labelText: 'Sort',
              border: OutlineInputBorder(),
            ),
            items: GlobalListSort.values
                .map(
                  (value) =>
                      DropdownMenuItem(value: value, child: Text(value.label)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onSortChanged(value);
            },
          ),
        ],
      ],
    );
  }
}
