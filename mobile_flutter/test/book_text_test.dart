import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/book_text.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('chapter headings are found', () {
    for (final h in [
      'CHAPTER I',
      'Chapter 12. The Return',
      'PART TWO',
      'IV.',
      '23',
      'THE ADVENTURE OF THE SPECKLED BAND',
      'Kapitel 3',
      'Capítulo primero',
    ]) {
      expect(isHeading(h), isTrue, reason: h);
    }
  });

  test('running text is not a heading', () {
    for (final p in [
      'It was a dark and stormy night.',
      '"Yes," said he.',
      'I AM HERE!',
      'and so on,',
      'Book me a seat?',
      'Book lovers often read late into the night, and that is fine by '
          'everyone in the house.',
    ]) {
      expect(isHeading(p), isFalse, reason: p);
    }
  });

  test('countWords', () {
    expect(countWords('  one two\nthree  '), 3);
    expect(countWords(''), 0);
  });

  test('reader pages are readable without glare', () {
    for (final t in [ReaderTheme.paper, ReaderTheme.sepia, ReaderTheme.night]) {
      final p = ReaderPalette.of(t, Brightness.light);
      final c = _contrast(p.ink, p.page);
      expect(c, inInclusiveRange(9, 16), reason: '$t body $c');
      expect(_contrast(p.muted, p.page), greaterThanOrEqualTo(3.5),
          reason: '$t muted');
      expect(p.page, isNot(const Color(0xFFFFFFFF)));
      expect(p.page, isNot(const Color(0xFF000000)));
    }
    expect(ReaderPalette.of(ReaderTheme.auto, Brightness.dark),
        same(ReaderPalette.night));
  });
}
