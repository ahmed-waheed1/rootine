import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/habits/domain/habit_model.dart';
import '../features/tracking/domain/completion_record.dart';
import '../features/tracking/domain/streak_calculator.dart';

part 'tracking_providers.g.dart';

// ── Data class ─────────────────────────────────────────────────────────────────

class DayStat {
  const DayStat({required this.date, required this.completed, required this.total});

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0.0 : completed / total;
}

// ── Private helpers ────────────────────────────────────────────────────────────

final _fmt = DateFormat('yyyy-MM-dd');

List<HabitModel> _activeHabits() => Hive.box<HabitModel>('habits')
    .values
    .where((h) => h.isActive && !h.isArchived)
    .toList();

DayStat _statForDay(
  DateTime dayUtc,
  List<HabitModel> habits,
  Box<CompletionRecord> box,
) {
  final dayIndex = dayUtc.weekday - 1; // 0=Mon … 6=Sun
  final scheduled = habits.where((h) => h.targetDays.contains(dayIndex)).toList();
  final dayKey = _fmt.format(dayUtc);
  final completed =
      scheduled.where((h) => box.containsKey('${h.id}__$dayKey')).length;
  return DayStat(date: dayUtc, completed: completed, total: scheduled.length);
}

List<DayStat> _computeWeeklyStats() {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  final habits = _activeHabits();
  final box = Hive.box<CompletionRecord>('completions');
  return List.generate(
    7,
    (i) => _statForDay(monday.add(Duration(days: i)), habits, box),
  );
}

Map<DateTime, DayStat> _computeLastNDays(int days) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final habits = _activeHabits();
  final box = Hive.box<CompletionRecord>('completions');

  final int n;
  if (days < 0) {
    // All time: start from earliest habit creation or completion date
    final habitDates = habits.map(
        (h) => DateTime.utc(h.createdAt.year, h.createdAt.month, h.createdAt.day));
    final completionDates = box.values.map((c) => c.date);
    final all = [...habitDates, ...completionDates];
    if (all.isEmpty) return {};
    final earliest = all.reduce((a, b) => a.isBefore(b) ? a : b);
    n = today.difference(earliest).inDays + 1;
  } else {
    n = days;
  }

  final result = <DateTime, DayStat>{};
  for (int i = n - 1; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    result[day] = _statForDay(day, habits, box);
  }
  return result;
}

// ── Reactive StreamProviders (auto-refresh on any Hive completion write) ────────

/// Weekly stats — re-emits whenever anything changes in the completions box.
final weeklyStatsProvider = StreamProvider<List<DayStat>>((ref) async* {
  final box = Hive.box<CompletionRecord>('completions');
  yield _computeWeeklyStats();
  await for (final _ in box.watch()) {
    yield _computeWeeklyStats();
  }
});

/// Last N days stats. N=-1 = all time. Re-emits on any completions write.
final lastNDaysProvider =
    StreamProvider.family<Map<DateTime, DayStat>, int>((ref, days) async* {
  final box = Hive.box<CompletionRecord>('completions');
  yield _computeLastNDays(days);
  await for (final _ in box.watch()) {
    yield _computeLastNDays(days);
  }
});

/// Selected analytics date range in days. -1 = all time. Default 30.
final analyticsRangeProvider = StateProvider<int>((ref) => 30);

// ── @riverpod providers ────────────────────────────────────────────────────────

@riverpod
List<CompletionRecord> completionsForHabit(
  CompletionsForHabitRef ref,
  String habitId,
) =>
    Hive.box<CompletionRecord>('completions')
        .values
        .where((c) => c.habitId == habitId)
        .toList();

@riverpod
int currentStreak(CurrentStreakRef ref, String habitId) {
  final completions = ref.watch(completionsForHabitProvider(habitId));
  final dates = completions.map((c) => c.date).toList();
  return StreakCalculator.currentStreak(dates);
}

@riverpod
int longestStreak(LongestStreakRef ref, String habitId) {
  final completions = ref.watch(completionsForHabitProvider(habitId));
  final dates = completions.map((c) => c.date).toList();
  return StreakCalculator.longestStreak(dates);
}

@riverpod
bool isCompletedToday(IsCompletedTodayRef ref, String habitId) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final key = '${habitId}__${_fmt.format(today)}';
  return Hive.box<CompletionRecord>('completions').containsKey(key);
}

@riverpod
Set<String> todayCompletedIds(TodayCompletedIdsRef ref) {
  final now = DateTime.now();
  final todayKey = _fmt.format(DateTime.utc(now.year, now.month, now.day));
  return Hive.box<CompletionRecord>('completions')
      .keys
      .cast<String>()
      .where((k) => k.endsWith('__$todayKey'))
      .map((k) => k.split('__').first)
      .toSet();
}

// ── Analytics providers ────────────────────────────────────────────────────────

@riverpod
int bestCurrentStreak(BestCurrentStreakRef ref) {
  final habits = _activeHabits();
  if (habits.isEmpty) return 0;
  return habits
      .map((h) => ref.watch(currentStreakProvider(h.id)))
      .fold(0, max);
}

@riverpod
int bestEverStreak(BestEverStreakRef ref) {
  final habits = _activeHabits();
  if (habits.isEmpty) return 0;
  return habits
      .map((h) => ref.watch(longestStreakProvider(h.id)))
      .fold(0, max);
}

/// Overall completion rate for the currently-selected analytics date range.
@riverpod
double last30DaysCompletionRate(Last30DaysCompletionRateRef ref) {
  final days = ref.watch(analyticsRangeProvider);
  final stats = ref.watch(lastNDaysProvider(days)).valueOrNull ?? {};
  final totalScheduled = stats.values.fold(0, (s, d) => s + d.total);
  if (totalScheduled == 0) return 0.0;
  final totalCompleted = stats.values.fold(0, (s, d) => s + d.completed);
  return totalCompleted / totalScheduled;
}

@riverpod
double habitLast30DaysRate(HabitLast30DaysRateRef ref, String habitId) {
  final habit = Hive.box<HabitModel>('habits')
      .values
      .where((h) => h.id == habitId)
      .firstOrNull;
  if (habit == null) return 0.0;

  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final box = Hive.box<CompletionRecord>('completions');

  int scheduled = 0;
  int completed = 0;
  for (int i = 0; i < 30; i++) {
    final day = today.subtract(Duration(days: i));
    if (!habit.targetDays.contains(day.weekday - 1)) continue;
    scheduled++;
    if (box.containsKey('${habitId}__${_fmt.format(day)}')) completed++;
  }
  return scheduled == 0 ? 0.0 : completed / scheduled;
}

// ── Invalidation helper ────────────────────────────────────────────────────────

/// Invalidates all providers that depend on a single habit's completion state.
/// weeklyStatsProvider and lastNDaysProvider auto-refresh via Hive stream —
/// no explicit invalidation needed for them.
void invalidateAllAnalytics(WidgetRef ref, String habitId) {
  // Cascades: completionsForHabit → currentStreak → bestCurrentStreak
  //                              → longestStreak  → bestEverStreak
  ref.invalidate(completionsForHabitProvider(habitId));
  ref.invalidate(todayCompletedIdsProvider);
  ref.invalidate(isCompletedTodayProvider(habitId));
  ref.invalidate(habitLast30DaysRateProvider(habitId));
  ref.invalidate(last30DaysCompletionRateProvider);
}
