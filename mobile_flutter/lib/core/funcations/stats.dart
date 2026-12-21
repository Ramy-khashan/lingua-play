import 'package:lingua_play/core/repository/models/models.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Streaks and totals from the daily activity rows.
class Stats {
  const Stats({
    required this.todayXp,
    required this.todayMinutes,
    required this.todayReviews,
    required this.streak,
    required this.bestStreak,
    required this.totalXp,
    required this.totalMinutes,
    required this.last7,
  });

  final int todayXp;
  final int todayMinutes;
  final int todayReviews;

  /// Days in a row with XP, counting today only once it has XP.
  final int streak;
  final int bestStreak;
  final int totalXp;
  final int totalMinutes;

  /// The last seven days, oldest first (empty days included).
  final List<DayActivity> last7;

  static const empty = Stats(
    todayXp: 0,
    todayMinutes: 0,
    todayReviews: 0,
    streak: 0,
    bestStreak: 0,
    totalXp: 0,
    totalMinutes: 0,
    last7: [],
  );

  factory Stats.from(List<DayActivity> list, {DateTime? now}) {
    final byDay = {for (final a in list) _day(a.day): a};
    final today = _day(now ?? DateTime.now());

    var streak = 0;
    var d = today;
    if ((byDay[d]?.xp ?? 0) == 0) d = DateTime(d.year, d.month, d.day - 1);
    while ((byDay[d]?.xp ?? 0) > 0) {
      streak++;
      d = DateTime(d.year, d.month, d.day - 1);
    }

    var best = 0, run = 0;
    DateTime? prev;
    final active = list
        .where((a) => a.xp > 0)
        .map((a) => _day(a.day))
        .toSet()
        .toList()
      ..sort();
    for (final day in active) {
      final next =
          prev == null ? null : DateTime(prev.year, prev.month, prev.day + 1);
      run = day == next ? run + 1 : 1;
      if (run > best) best = run;
      prev = day;
    }

    final t = byDay[today];
    return Stats(
      todayXp: t?.xp ?? 0,
      todayMinutes: t?.minutes ?? 0,
      todayReviews: t?.reviews ?? 0,
      streak: streak,
      bestStreak: best < streak ? streak : best,
      totalXp: list.fold(0, (s, a) => s + a.xp),
      totalMinutes: list.fold(0, (s, a) => s + a.minutes),
      last7: [
        for (var i = 6; i >= 0; i--)
          byDay[DateTime(today.year, today.month, today.day - i)] ??
              DayActivity(
                  day: DateTime(today.year, today.month, today.day - i)),
      ],
    );
  }
}
