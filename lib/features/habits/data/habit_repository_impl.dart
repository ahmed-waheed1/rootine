import 'package:hive_flutter/hive_flutter.dart';
import '../domain/habit_model.dart';

class HabitRepositoryImpl {
  Box<HabitModel> get _box => Hive.box<HabitModel>('habits');

  List<HabitModel> getAll() => _box.values.toList();

  List<HabitModel> getActive() =>
      _box.values.where((h) => h.isActive && !h.isArchived).toList();

  HabitModel? getById(String id) =>
      _box.values.where((h) => h.id == id).firstOrNull;

  Future<void> save(HabitModel habit) => _box.put(habit.id, habit);

  Future<void> delete(String id) => _box.delete(id);
}
