import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingua_play/core/funcations/level_estimator.dart';

/// Simulated learner at [trueScore] (0..6) answering an item at [item].
bool answers(Random rnd, double trueScore, int item) {
  final x = 2.4 * (trueScore - item - 0.5 + 0.5); // same shape as the model
  final p = 0.25 + 0.75 / (1 + exp(-x));
  return rnd.nextDouble() < p;
}

({double exact, double withinOne}) simulate({
  required int minItems,
  required int maxItems,
  int runs = 400,
  int seed = 7,
}) {
  final rnd = Random(seed);
  var exact = 0, near = 0, total = 0;
  for (var level = 0; level < 6; level++) {
    for (var r = 0; r < runs; r++) {
      final trueScore = level + 0.15 + rnd.nextDouble() * 0.7;
      final est = LevelEstimator();
      while (!est.isDone(minItems: minItems, maxItems: maxItems)) {
        final item = est.nextLevel();
        est.update(item, answers(rnd, trueScore, item));
      }
      final got = est.score.floor();
      if (got == level) exact++;
      if ((got - level).abs() <= 1) near++;
      total++;
    }
  }
  return (exact: exact / total, withinOne: near / total);
}

void main() {
  test('starts uniform and moves up on correct answers', () {
    final e = LevelEstimator();
    expect(e.score, closeTo(3.0, 0.01));
    for (var i = 0; i < 6; i++) {
      e.update(5, true);
    }
    expect(e.mode, greaterThanOrEqualTo(4));
  });

  test('moves down on wrong answers at easy levels', () {
    final e = LevelEstimator();
    for (var i = 0; i < 6; i++) {
      e.update(1, false);
    }
    expect(e.mode, lessThanOrEqualTo(1));
  });

  test('around() centres the prior on a known score', () {
    expect(LevelEstimator.around(4.5).mode, 4);
  });

  test('nextLevel respects available levels', () {
    final e = LevelEstimator();
    expect({0, 5}, contains(e.nextLevel(available: {0, 5})));
  });

  test(
      'one objective section (12–16 items) places most learners within one level',
      () {
    final r = simulate(minItems: 12, maxItems: 16);
    // ignore: avoid_print
    print(
        'single section: exact ${(r.exact * 100).round()}%, ±1 ${(r.withinOne * 100).round()}%');
    expect(r.withinOne, greaterThan(0.95));
    expect(r.exact, greaterThan(0.6));
  });
}
