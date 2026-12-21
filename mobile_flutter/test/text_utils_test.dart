import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/core/repository/models/models.dart';

Cue c(int s, int e, String t) => Cue(startMs: s, endMs: e, text: t);

void main() {
  group('mergeCues', () {
    test('splits run-on fragments at sentence ends', () {
      // YouTube-style fragments that cut sentences in half.
      final cues = mergeCues([
        c(0, 3000, 'we accept card and cash. Here is my card.'),
        c(3000, 6000, 'Thank you. Done. Here is your receipt. Great. Thank'),
        c(6000, 9000, 'you very much. You are welcome.'),
      ]);
      final texts = cues.map((c) => c.text).toList();
      expect(texts.first, 'we accept card and cash.');
      expect(texts, contains('Great. Thank you very much.'));
      for (final t in texts) {
        expect(t.split(' ').length, lessThanOrEqualTo(22));
      }
    });

    test('keeps cues ordered and non-overlapping', () {
      final cues = mergeCues([
        c(0, 2000, 'Hello there my friend.'),
        c(1500, 4000, 'How are you doing today?'),
      ]);
      for (var i = 0; i < cues.length - 1; i++) {
        expect(cues[i].endMs, lessThanOrEqualTo(cues[i + 1].startMs));
      }
    });

    test('does not split after abbreviations or initials', () {
      final cues =
          mergeCues([c(0, 4000, 'I met Mr. Smith and J. K. Rowling today.')]);
      expect(cues.single.text, 'I met Mr. Smith and J. K. Rowling today.');
    });

    test('splits on long pauses even without punctuation', () {
      final cues = mergeCues([
        c(0, 1000, 'first part here'),
        c(4000, 5000, 'second part here'),
      ]);
      expect(cues.length, 2);
    });

    test('caps very long unpunctuated speech', () {
      final words = List.generate(60, (i) => 'word$i').join(' ');
      final cues = mergeCues([c(0, 20000, words)]);
      expect(cues.length, greaterThan(2));
    });
  });

  test('splitParagraphs drops Gutenberg page markers', () {
    final p = splitParagraphs('will be secured. <p 8>\n\nNext [Pg 12] part.');
    expect(p, ['will be secured.', 'Next part.']);
  });
}
