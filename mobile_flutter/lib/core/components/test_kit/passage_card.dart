import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/test_kit/ltr_text.dart';

/// A reading passage (or a listening script once revealed), set like a
/// printed page.
class PassageCard extends StatelessWidget {
  const PassageCard(
      {super.key, required this.text, this.title = '', this.label});
  final String text;
  final String title;

  /// Small heading above, e.g. "Conversation script".
  final String? label;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(label!,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            if (title.isNotEmpty)
              LtrText(title,
                  style: const TextStyle(
                      fontFamily: Brand.readingFont,
                      fontWeight: FontWeight.w700,
                      fontSize: 18)),
            const SizedBox(height: 8),
            LtrText(text,
                style: const TextStyle(
                    fontFamily: Brand.readingFont,
                    fontSize: 16.5,
                    height: 1.65)),
          ]),
        ),
      );
}
