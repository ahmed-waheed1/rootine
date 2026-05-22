import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/tracking/domain/completion_record.dart';
import '../features/tracking/domain/streak_calculator.dart';

part 'tracking_providers.g.dart';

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
  final key = '${habitId}__${DateFormat('yyyy-MM-dd').format(today)}';
  return Hive.box<CompletionRecord>('completions').containsKey(key);
}

/// Set of habitIds that have a completion record for today.
/// Keyed via box keys to avoid deserializing every record.
@riverpod
Set<String> todayCompletedIds(TodayCompletedIdsRef ref) {
  final now = DateTime.now();
  final todayKey = DateFormat('yyyy-MM-dd').format(
    DateTime.utc(now.year, now.month, now.day),
  );
  return Hive.box<CompletionRecord>('completions')
      .keys
      .cast<String>()
      .where((k) => k.endsWith('__$todayKey'))
      .map((k) => k.split('__').first)
      .toSet();
}
