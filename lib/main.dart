import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'features/habits/domain/habit_model.dart';
import 'features/tracking/domain/completion_record.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(HabitModelAdapter());
  Hive.registerAdapter(CompletionRecordAdapter());
  await Hive.openBox<HabitModel>('habits');
  await Hive.openBox<CompletionRecord>('completions');

  tz.initializeTimeZones();

  runApp(const ProviderScope(child: RootineApp()));
}
