import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'features/habits/domain/habit_model.dart';
import 'providers/notification_providers.dart';
import 'providers/theme_provider.dart';
import 'shared/router/app_router.dart';
import 'shared/theme/app_theme.dart';

class RootineApp extends ConsumerStatefulWidget {
  const RootineApp({super.key});

  @override
  ConsumerState<RootineApp> createState() => _RootineAppState();
}

class _RootineAppState extends ConsumerState<RootineApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: _rescheduleAllReminders,
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _rescheduleAllReminders() async {
    final svc = ref.read(notificationServiceProvider);
    final habits = Hive.box<HabitModel>('habits')
        .values
        .where((h) => h.isActive && !h.isArchived && h.reminderTime != null)
        .toList();
    for (final habit in habits) {
      await svc.scheduleReminder(
        id: habit.notificationId,
        habitName: habit.name,
        reminderTime: habit.reminderTime!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp.router(
        title: 'Rootine',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
