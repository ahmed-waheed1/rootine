import 'package:hive/hive.dart';

part 'habit_model.g.dart';

@HiveType(typeId: 0)
class HabitModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  /// Stored as `Color.value` (int).
  @HiveField(3)
  int colorValue;

  /// Code point of the Iconsax icon (e.g. `Iconsax.home.codePoint`).
  @HiveField(4)
  int iconCodePoint;

  /// Minutes since midnight (hour * 60 + minute). Null means no reminder.
  @HiveField(5)
  int? reminderTime;

  @HiveField(6)
  bool isActive;

  @HiveField(7)
  DateTime createdAt;

  HabitModel({
    required this.id,
    required this.name,
    this.description,
    required this.colorValue,
    required this.iconCodePoint,
    this.reminderTime,
    this.isActive = true,
    required this.createdAt,
  });
}
