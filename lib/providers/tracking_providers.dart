import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/habits/domain/habit_model.dart';
import '../features/tracking/domain/completion_record.dart';
import '../features/tracking/domain/streak_calculator.dart';

part 'tracking_providers.g.dart';

// ── Data class ────────────────────────────────────────────────────────────────

class DayStat {
  const DayStat({required this.date, required this.completed, required this.total});

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0.0 : completed / total;
}

// ── Helpers ───────────────────────────────────────────────────────────────────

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

// ── Existing providers ────────────────────────────────────────────────────────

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

// ── Analytics providers ───────────────────────────────────────────────────────

/// Stats for each day of the current Mon–Sun week.
@riverpod
List<DayStat> weeklyStats(WeeklyStatsRef ref) {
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

/// Stats for each of the last 30 days (oldest key first).
@riverpod
Map<DateTime, DayStat> last30Days(Last30DaysRef ref) {
  final now = DateTime.now();
  final today = DateTime.utc(now.year, now.month, now.day);
  final habits = _activeHabits();
  final box = Hive.box<CompletionRecord>('completions');
  final result = <DateTime, DayStat>{};
  for (int i = 29; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    result[day] = _statForDay(day, habits, box);
  }
  return result;
}

/// Highest current streak across all active habits.
@riverpod
int bestCurrentStreak(BestCurrentStreakRef ref) {
  final habits = _activeHabits();
  if (habits.isEmpty) return 0;
  return habits
      .map((h) => ref.watch(currentStreakProvider(h.id)))
      .fold(0, max);
}

/// Highest all-time longest streak across all active habits.
@riverpod
int bestEverStreak(BestEverStreakRef ref) {
  final habits = _activeHabits();
  if (habits.isEmpty) return 0;
  return habits
      .map((h) => ref.watch(longestStreakProvider(h.id)))
      .fold(0, max);
}

/// Overall completion rate across all habits for the last 30 days (0.0–1.0).
@riverpod
double last30DaysCompletionRate(Last30DaysCompletionRateRef ref) {
  final stats = ref.watch(last30DaysProvider);
  final totalScheduled = stats.values.fold(0, (s, d) => s + d.total);
  if (totalScheduled == 0) return 0.0;
  final totalCompleted = stats.values.fold(0, (s, d) => s + d.completed);
  return totalCompleted / totalScheduled;
}

/// Completion rate for a single habit over the last 30 days (0.0–1.0).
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
