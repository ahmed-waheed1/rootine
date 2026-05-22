import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/habits/domain/habit_model.dart';

part 'habit_providers.g.dart';

@riverpod
List<HabitModel> habits(HabitsRef ref) =>
    Hive.box<HabitModel>('habits').values
        .where((h) => h.isActive && !h.isArchived)
        .toList();

@riverpod
HabitModel? habitById(HabitByIdRef ref, String id) =>
    Hive.box<HabitModel>('habits').values.where((h) => h.id == id).firstOrNull;
