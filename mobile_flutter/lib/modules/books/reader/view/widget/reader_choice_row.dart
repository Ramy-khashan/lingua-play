import 'package:flutter/material.dart';

/// A labelled choice of three (line spacing, margins).
class ReaderChoiceRow<T> extends StatelessWidget {
  const ReaderChoiceRow({
    super.key,
    required this.label,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(label,
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
      const SizedBox(height: 8),
      SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [
          for (var i = 0; i < values.length; i++)
            ButtonSegment(value: values[i], label: Text(labels[i])),
        ],
        selected: {selected},
        onSelectionChanged: (s) => onSelected(s.first),
      ),
    ]);
  }
}
