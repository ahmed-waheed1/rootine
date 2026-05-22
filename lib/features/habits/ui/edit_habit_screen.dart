import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/habit_providers.dart';
import 'habit_form.dart';

class EditHabitScreen extends ConsumerWidget {
  const EditHabitScreen({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitByIdProvider(habitId));

    if (habit == null) {
      return const Scaffold(
        body: Center(child: Text('Habit not found')),
      );
    }

    return HabitForm(initial: habit);
  }
}
