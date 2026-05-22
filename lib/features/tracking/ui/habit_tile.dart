import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import '../../../features/habits/data/habit_repository_impl.dart';
import '../../../features/habits/domain/habit_model.dart';
import '../../../features/tracking/data/tracking_repository_impl.dart';
import '../../../features/tracking/domain/completion_record.dart';
import '../../../providers/habit_providers.dart';
import '../../../providers/tracking_providers.dart';
import '../../../shared/icons/iconsax.dart';

class HabitTile extends ConsumerWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.isCompleted,
  });

  final HabitModel habit;
  final bool isCompleted;

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _complete(WidgetRef ref) async {
    if (isCompleted) return;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    await TrackingRepositoryImpl().record(
      CompletionRecord(habitId: habit.id, date: today, completedAt: now),
    );
    _invalidate(ref);
  }

  Future<void> _uncomplete(BuildContext context, WidgetRef ref) async {
    if (!isCompleted) return;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    await TrackingRepositoryImpl().unrecord(habit.id, today);
    _invalidate(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${habit.name} marked as incomplete'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    await HabitRepositoryImpl().delete(habit.id);
    ref.invalidate(habitsProvider);
    ref.invalidate(todayCompletedIdsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${habit.name} deleted')));
    }
  }

  void _invalidate(WidgetRef ref) {
    ref.invalidate(todayCompletedIdsProvider);
    ref.invalidate(completionsForHabitProvider(habit.id));
    ref.invalidate(currentStreakProvider(habit.id));
    ref.invalidate(isCompletedTodayProvider(habit.id));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(currentStreakProvider(habit.id));
    final habitColor = Color(habit.colorValue);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Slidable(
        key: ValueKey(habit.id),
        startActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.22,
          children: [
            SlidableAction(
              onPressed: (_) => context.pushNamed(
                'editHabit',
                pathParameters: {'id': habit.id},
              ),
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              icon: Iconsax.edit,
              label: 'Edit',
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.22,
          children: [
            SlidableAction(
              onPressed: (_) => _delete(context, ref),
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              icon: Iconsax.trash,
              label: 'Delete',
            ),
          ],
        ),
        child: GestureDetector(
          onLongPress: isCompleted ? () => _uncomplete(context, ref) : null,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 6.h,
              ),
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor: habitColor.withValues(alpha: 0.15),
                child: Icon(
                  // ignore: non_const_argument_for_const_parameter
                  IconData(habit.iconCodePoint, fontFamily: 'IconsaxPlusLinear'),
                  color: habitColor,
                  size: 22.r,
                ),
              ),
              title: Text(
                habit.name,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15.sp,
                ),
              ),
              subtitle: Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: _StreakBadge(streak: streak, color: habitColor),
              ),
              trailing: GestureDetector(
                onTap: () => _complete(ref),
                onLongPress:
                    isCompleted ? () => _uncomplete(context, ref) : null,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(4.r),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isCompleted
                          ? IconsaxBold.tick_circle
                          : Iconsax.tick_circle,
                      key: ValueKey(isCompleted),
                      color: isCompleted
                          ? const Color(0xFF1D9E75)
                          : Theme.of(context).colorScheme.outline,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Streak badge ──────────────────────────────────────────────────────────────

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak, required this.color});

  final int streak;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(
            '🔥 $streak day${streak == 1 ? '' : 's'}',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
