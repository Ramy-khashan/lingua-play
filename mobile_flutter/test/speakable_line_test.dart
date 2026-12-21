import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_play/core/funcations/text_utils.dart';

void main() {
  test('drops caption speaker markers and sound tags', () {
    expect(speakableLine('>> Welcome. Before we begin training, we must eat.'),
        'Welcome. Before we begin training, we must eat.');
    expect(speakableLine('Where am I? >> We\'re in the land of toads.'),
        'Where am I? We\'re in the land of toads.');
    expect(speakableLine('[Music] ♪ la la ♪ - Hey there (laughs)'),
        'la la Hey there');
  });

  test('keeps hyphenated words', () {
    expect(speakableLine('a well-known self-made man'),
        'a well-known self-made man');
  });
}
