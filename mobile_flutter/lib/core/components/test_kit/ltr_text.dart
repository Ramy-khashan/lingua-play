import 'package:flutter/material.dart';

/// Text in the language being learned (always left-to-right).
class LtrText extends StatelessWidget {
  const LtrText(this.text,
      {super.key, this.style, this.align = TextAlign.left});
  final String text;
  final TextStyle? style;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Text(text, style: style, textAlign: align),
      );
}
