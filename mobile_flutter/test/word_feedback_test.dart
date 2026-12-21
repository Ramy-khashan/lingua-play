import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';

void main() {
  test('exact words are good, missing ones missed', () {
    expect(wordFeedback('I like green tea', 'I like tea'),
        [WordMark.good, WordMark.good, WordMark.missed, WordMark.good]);
  });

  test('similar words count as close', () {
    // wrong ending, and an accent the recognizer dropped
    expect(wordFeedback('Que désirez-vous', 'que désiré vous'),
        [WordMark.good, WordMark.close, WordMark.good]);
  });

  test('unrelated words are missed, not close', () {
    expect(wordFeedback('baguette', 'croissant'), [WordMark.missed]);
  });

  test('a close word is used only once', () {
    expect(wordFeedback('walk walked', 'walks'),
        [WordMark.close, WordMark.missed]);
  });
}
