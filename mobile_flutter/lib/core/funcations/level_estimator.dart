import 'dart:math';

/// Adaptive (computerized-adaptive-testing style) level estimator.
///
/// Keeps a probability for each CEFR level (A1..C2). Every answer updates
/// it with Bayes' rule using a simple item-response model: a learner at
/// level L usually answers items at level ≤ L and usually misses items
/// above L, with some guessing. The next question is picked where the
/// estimate is least certain, so the test converges fast and precisely.
class LevelEstimator {
  LevelEstimator({List<double>? prior, this.guess = 0.25, this.slope = 2.4})
      : _p = List.of(prior ?? List.filled(levels, 1 / levels)) {
    _normalize();
  }

  /// Prior centred on a known level (weekly re-tests), still open-minded.
  factory LevelEstimator.around(double score, {double guess = 0.25}) {
    final p = List.generate(levels, (l) {
      final d = (l + 0.5) - score;
      return 0.08 + exp(-d * d / 1.2);
    });
    return LevelEstimator(prior: p, guess: guess);
  }

  static const levels = 6;

  final double guess;
  final double slope;
  final List<double> _p;
  int answered = 0;
  int correct = 0;

  List<double> get distribution => List.unmodifiable(_p);

  /// P(correct | learner level [l], item level [item]).
  double pCorrect(int l, int item) {
    final x = slope * (l - item + 0.5);
    return guess + (1 - guess) / (1 + exp(-x));
  }

  void update(int itemLevel, bool isCorrect) {
    for (var l = 0; l < levels; l++) {
      final pc = pCorrect(l, itemLevel);
      _p[l] *= isCorrect ? pc : (1 - pc);
    }
    _normalize();
    answered++;
    if (isCorrect) correct++;
  }

  void _normalize() {
    final s = _p.fold<double>(0, (a, b) => a + b);
    for (var i = 0; i < levels; i++) {
      _p[i] = s == 0 ? 1 / levels : _p[i] / s;
    }
  }

  /// Most likely level index.
  int get mode {
    var best = 0;
    for (var i = 1; i < levels; i++) {
      if (_p[i] > _p[best]) best = i;
    }
    return best;
  }

  double get confidence => _p[mode];

  /// Continuous score 0..6: expected level + where inside it.
  double get score {
    var mean = 0.0;
    for (var l = 0; l < levels; l++) {
      mean += _p[l] * (l + 0.5);
    }
    return mean.clamp(0.0, 5.99);
  }

  /// Expected entropy after asking an item at [itemLevel] (lower = better).
  double _expectedEntropy(int itemLevel) {
    double entropyAfter(bool c) {
      final q = List.generate(levels, (l) {
        final pc = pCorrect(l, itemLevel);
        return _p[l] * (c ? pc : 1 - pc);
      });
      final s = q.fold<double>(0, (a, b) => a + b);
      if (s == 0) return 0;
      var h = 0.0;
      for (final v in q) {
        final x = v / s;
        if (x > 0) h -= x * log(x);
      }
      return h;
    }

    var pc = 0.0;
    for (var l = 0; l < levels; l++) {
      pc += _p[l] * pCorrect(l, itemLevel);
    }
    return pc * entropyAfter(true) + (1 - pc) * entropyAfter(false);
  }

  /// Best item level to ask next, among [available] levels.
  int nextLevel({Set<int>? available}) {
    final options = available ?? {for (var i = 0; i < levels; i++) i};
    var best = options.first;
    var bestH = double.infinity;
    for (final lvl in options) {
      final h = _expectedEntropy(lvl);
      // Tie-break toward the current estimate (feels fairer to learners).
      final tie = (lvl - score).abs() * 1e-6;
      if (h + tie < bestH) {
        bestH = h + tie;
        best = lvl;
      }
    }
    return best;
  }

  /// Stop when sure enough (after a minimum) or out of questions.
  bool isDone(
          {required int minItems,
          required int maxItems,
          double target = 0.8}) =>
      answered >= maxItems || (answered >= minItems && confidence >= target);
}
