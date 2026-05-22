import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'features/habits/domain/habit_model.dart';
import 'features/reminders/data/notification_service.dart';
import 'features/tracking/domain/completion_record.dart';
import 'providers/theme_provider.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(HabitModelAdapter());
  Hive.registerAdapter(CompletionRecordAdapter());
  await Hive.openBox<HabitModel>('habits');
  await Hive.openBox<CompletionRecord>('completions');
  await Hive.openBox('settings');

  tz.initializeTimeZones();
  await Permission.notification.request();
  await NotificationService().init();

  final themeIndex = (Hive.box('settings').get('theme_mode') as int?) ?? 0;
  final savedTheme = ThemeMode.values[themeIndex.clamp(0, 2)];

  runApp(
    ProviderScope(
      overrides: [themeProvider.overrideWith((ref) => savedTheme)],
      child: const RootineApp(),
    ),
  );
}
