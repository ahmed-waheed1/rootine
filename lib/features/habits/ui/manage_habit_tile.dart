import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import '../../../features/habits/data/habit_repository_impl.dart';
import '../../../features/habits/domain/habit_model.dart';
import '../../../providers/habit_providers.dart';
import '../../../providers/notification_providers.dart';
import '../../../providers/tracking_providers.dart';
import '../../../shared/icons/iconsax.dart';
import '../../../shared/widgets/app_snack_bar.dart';

class ManageHabitTile extends ConsumerWidget {
  const ManageHabitTile({super.key, required this.habit});

  final HabitModel habit;

  // ── Helpers ───────────────────────────────────────────────────────────────

  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  String _buildSubtitle() {
    final dayStr = habit.targetDays.length == 7
        ? 'Every day'
        : habit.targetDays.map((i) => _dayNames[i]).join(', ');

    final rt = habit.reminderTime;
    if (rt == null) return dayStr;

    final h = rt ~/ 60;
    final m = rt % 60;
    final period = h < 12 ? 'AM' : 'PM';
    final hour = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    final timeStr = '$hour:${m.toString().padLeft(2, '0')} $period';
    return '$dayStr · ⏰ $timeStr';
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    habit.isArchived = true;
    await HabitRepositoryImpl().save(habit);
    ref.invalidate(habitsProvider);
    invalidateAllAnalytics(ref, habit.id);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      '${habit.name} archived',
      action: SnackBarAction(
        label: 'Undo',
        textColor: Colors.white,
        onPressed: () async {
          habit.isArchived = false;
          await HabitRepositoryImpl().save(habit);
          ref.invalidate(habitsProvider);
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${habit.name}"?'),
        content: const Text(
          'This will remove the habit and all its completion history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await HabitRepositoryImpl().delete(habit.id);
    final svc = ref.read(notificationServiceProvider);
    await svc.cancelReminder(habit.notificationId);
    ref.invalidate(habitsProvider);
    invalidateAllAnalytics(ref, habit.id);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitColor = Color(habit.colorValue);
    final streak = ref.watch(currentStreakProvider(habit.id));

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Slidable(
        key: ValueKey(habit.id),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.44,
          children: [
            SlidableAction(
              onPressed: (_) => _archive(context, ref),
              backgroundColor: const Color(0xFFFFA000),
              foregroundColor: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                bottomLeft: Radius.circular(16.r),
              ),
              icon: Iconsax.archive,
              label: 'Archive',
            ),
            SlidableAction(
              onPressed: (_) => _confirmDelete(context, ref),
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(16.r),
                bottomRight: Radius.circular(16.r),
              ),
              icon: Iconsax.trash,
              label: 'Delete',
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () =>
              context.pushNamed('editHabit', pathParameters: {'id': habit.id}),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor: habitColor.withValues(alpha: 0.15),
                child: Icon(
                  // ignore: non_const_argument_for_const_parameter
                  IconData(habit.iconCodePoint,
                      fontFamily: 'IconsaxPlusLinear',
                      fontPackage: 'iconsax_plus'),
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
                child: Text(
                  _buildSubtitle(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
                  ),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StreakBadge(streak: streak, color: habitColor),
                  SizedBox(width: 8.w),
                  Icon(
                    Iconsax.arrow_right_3,
                    size: 18.r,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.35),
                  ),
                ],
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
    return Container(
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
    );
  }
}
