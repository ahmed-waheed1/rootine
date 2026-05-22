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

  /// Stored as `Color.toARGB32()` (int).
  @HiveField(3)
  int colorValue;

  /// Code point of the Iconsax icon (e.g. `Iconsax.heart.codePoint`).
  @HiveField(4)
  int iconCodePoint;

  /// Minutes since midnight (hour * 60 + minute). Null means no reminder.
  @HiveField(5)
  int? reminderTime;

  @HiveField(6)
  bool isActive;

  @HiveField(7)
  DateTime createdAt;

  /// Day indices the habit targets: 0 = Monday … 6 = Sunday.
  /// Defaults to every day for backwards-compat with pre-field-8 records.
  @HiveField(8)
  List<int> targetDays;

  /// True when the user has archived this habit (hidden from active views).
  /// Defaults to false for backwards-compat with pre-field-9 records.
  @HiveField(9)
  bool isArchived;

  HabitModel({
    required this.id,
    required this.name,
    this.description,
    required this.colorValue,
    required this.iconCodePoint,
    this.reminderTime,
    this.isActive = true,
    required this.createdAt,
    List<int>? targetDays,
    this.isArchived = false,
  }) : targetDays = targetDays ?? [0, 1, 2, 3, 4, 5, 6];

  /// Stable notification ID derived from the habit UUID.
  int get notificationId => id.hashCode.abs();
}
