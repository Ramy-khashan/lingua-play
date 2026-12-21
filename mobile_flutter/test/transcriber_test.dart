import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_play/core/repository/transcriber.dart';

void main() {
  group('parseClock', () {
    test('reads common formats', () {
      expect(parseClock('0:07.5'), 7500);
      expect(parseClock('12:03.0'), 723000);
      expect(parseClock('75:40.2'), 4540200);
      expect(parseClock('1:02:03'), 3723000);
      expect(parseClock('02:03,500'), 123500);
      expect(parseClock(12.5), 12500);
      expect(parseClock('abc'), isNull);
      expect(parseClock(null), isNull);
    });
  });

  group('clockCandidates', () {
    test('offers MM:SS:cc reading for 3-part stamps', () {
      // Model wrote 16.36 s as "00:16:36".
      expect(clockCandidates('00:16:36'), contains(16360));
      expect(clockCandidates('00:16:36').first, 996000);
    });
  });

  group('repairTimes', () {
    test('interpolates missing starts and fixes ends', () {
      final cues = Transcriber.repairTimes([
        (s: 1000, e: 3000, t: 'a'),
        (s: null, e: null, t: 'b'),
        (s: 5000, e: 4000, t: 'c'), // end before start
      ], 0, 10000);
      expect(cues.map((c) => c.startMs), [1000, 3000, 5000]);
      expect(cues[1].endMs, 5000);
      expect(cues[2].endMs, 7500);
    });

    test('drops out-of-order starts and keeps order', () {
      final cues = Transcriber.repairTimes([
        (s: 10000, e: null, t: 'a'),
        (s: 2000, e: null, t: 'b'), // went backwards
        (s: 14000, e: null, t: 'c'),
      ], 0, 20000);
      final starts = cues.map((c) => c.startMs).toList();
      expect(starts, [10000, 12000, 14000]);
    });
  });
}
