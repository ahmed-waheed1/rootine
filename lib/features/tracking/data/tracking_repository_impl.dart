import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../domain/completion_record.dart';

class TrackingRepositoryImpl {
  Box<CompletionRecord> get _box => Hive.box<CompletionRecord>('completions');

  static final _fmt = DateFormat('yyyy-MM-dd');

  static String _key(String habitId, DateTime date) =>
      '${habitId}__${_fmt.format(date)}';

  List<CompletionRecord> getForHabit(String habitId) =>
      _box.values.where((c) => c.habitId == habitId).toList();

  bool isCompletedOn(String habitId, DateTime date) =>
      _box.containsKey(_key(habitId, date));

  Future<void> record(CompletionRecord record) =>
      _box.put(_key(record.habitId, record.date), record);

  Future<void> unrecord(String habitId, DateTime date) =>
      _box.delete(_key(habitId, date));
}
