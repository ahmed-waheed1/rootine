import 'package:hive/hive.dart';

part 'completion_record.g.dart';

@HiveType(typeId: 1)
class CompletionRecord {
  @HiveField(0)
  final String habitId;

  /// UTC midnight-normalised date: `DateTime.utc(year, month, day)`.
  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final DateTime completedAt;

  CompletionRecord({
    required this.habitId,
    required this.date,
    required this.completedAt,
  });
}
