import 'package:flutter/material.dart';

/// A labelled slider between two small marks (e.g. a dim and a bright sun).
class ReaderSliderRow extends StatelessWidget {
  const ReaderSliderRow({
    super.key,
    required this.label,
    required this.start,
    required this.end,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final Widget start;
  final Widget end;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
      DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onSurface),
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onSurface),
          child: Row(children: [
            SizedBox(width: 28, child: Center(child: start)),
            Expanded(
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions,
                semanticFormatterCallback: (v) => '$label ${v.round()}',
                onChanged: onChanged,
              ),
            ),
            SizedBox(width: 28, child: Center(child: end)),
          ]),
        ),
      ),
    ]);
  }
}
