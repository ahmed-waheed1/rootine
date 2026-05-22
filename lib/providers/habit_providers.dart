import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/habits/domain/habit_model.dart';

part 'habit_providers.g.dart';

// ── Sort order ─────────────────────────────────────────────────────────────────

enum HabitSortOrder { dateCreated, nameAsc, nameDesc, streakHigh, streakLow }

final sortOrderProvider = StateProvider<HabitSortOrder>((ref) {
  final index = (Hive.box('settings').get('habit_sort') as int?) ?? 0;
  return HabitSortOrder.values[index.clamp(0, HabitSortOrder.values.length - 1)];
});

// ── Habit providers ────────────────────────────────────────────────────────────

@riverpod
List<HabitModel> habits(HabitsRef ref) =>
    Hive.box<HabitModel>('habits').values
        .where((h) => h.isActive && !h.isArchived)
        .toList();

@riverpod
HabitModel? habitById(HabitByIdRef ref, String id) =>
    Hive.box<HabitModel>('habits').values.where((h) => h.id == id).firstOrNull;
