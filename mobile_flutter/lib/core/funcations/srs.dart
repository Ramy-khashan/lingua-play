import 'dart:math';

import 'package:lingua_play/core/repository/models/models.dart';

enum ReviewGrade { again, hard, good, easy }

class SrsState {
  const SrsState({
    required this.ease,
    required this.intervalDays,
    required this.reps,
    required this.lapses,
    required this.dueAt,
  });

  final double ease;
  final int intervalDays;
  final int reps;
  final int lapses;
  final DateTime dueAt;

  factory SrsState.of(SavedWord w) => SrsState(
        ease: w.ease,
        intervalDays: w.intervalDays,
        reps: w.reps,
        lapses: w.lapses,
        dueAt: w.dueAt,
      );
}

/// Simple, battle-tested SM-2 variant (like Anki).
SrsState scheduleNext(SrsState s, ReviewGrade g, {DateTime? now}) {
  final t = now ?? DateTime.now();
  switch (g) {
    case ReviewGrade.again:
      return SrsState(
        ease: max(1.3, s.ease - 0.2),
        intervalDays: 0,
        reps: 0,
        lapses: s.lapses + 1,
        dueAt: t.add(const Duration(minutes: 10)),
      );
    case ReviewGrade.hard:
      final i = s.reps == 0 ? 1 : max(1, (s.intervalDays * 1.2).round());
      return SrsState(
        ease: max(1.3, s.ease - 0.15),
        intervalDays: i,
        reps: s.reps + 1,
        lapses: s.lapses,
        dueAt: t.add(Duration(days: i)),
      );
    case ReviewGrade.good:
      final i = s.reps == 0
          ? 1
          : s.reps == 1
              ? 3
              : max(s.intervalDays + 1, (s.intervalDays * s.ease).round());
      return SrsState(
        ease: s.ease,
        intervalDays: i,
        reps: s.reps + 1,
        lapses: s.lapses,
        dueAt: t.add(Duration(days: i)),
      );
    case ReviewGrade.easy:
      final i = s.reps == 0
          ? 4
          : max(s.intervalDays + 2, (s.intervalDays * s.ease * 1.3).round());
      return SrsState(
        ease: s.ease + 0.15,
        intervalDays: i,
        reps: s.reps + 1,
        lapses: s.lapses,
        dueAt: t.add(Duration(days: i)),
      );
  }
}

enum IntervalUnit { minutes, hours, days, months }

/// How long until [next] is due, in the unit that reads best.
(int, IntervalUnit) intervalOf(SrsState next, {DateTime? now}) {
  final d = next.dueAt.difference(now ?? DateTime.now());
  final minutes = max(1, (d.inSeconds / 60).round());
  if (minutes < 60) return (minutes, IntervalUnit.minutes);
  final hours = (minutes / 60).round();
  if (hours < 24) return (hours, IntervalUnit.hours);
  final days = (hours / 24).round();
  if (days < 30) return (days, IntervalUnit.days);
  return ((days / 30).round(), IntervalUnit.months);
}
