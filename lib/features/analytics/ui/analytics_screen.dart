import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../providers/habit_providers.dart';
import '../../../providers/tracking_providers.dart';
import '../../../shared/icons/iconsax.dart';
import 'heatmap_widget.dart';
import 'weekly_bar_chart.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  void _openRangeSheet(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (_) => const _RangeSheet(),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Progress',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22.sp),
        ),
        actions: [
          IconButton(
            onPressed: () => _openRangeSheet(context),
            icon: const Icon(Iconsax.calendar_1),
            tooltip: 'Date range',
          ),
          SizedBox(width: 4.w),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OverviewRow(),
            SizedBox(height: 24.h),
            _Card(child: const WeeklyBarChart()),
            SizedBox(height: 16.h),
            _Card(child: const HeatmapWidget()),
            SizedBox(height: 16.h),
            _BreakdownSection(),
          ],
        ),
      ),
    );
  }
}

// ── Overview row ──────────────────────────────────────────────────────────────

class _OverviewRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentStreak = ref.watch(bestCurrentStreakProvider);
    final bestEver = ref.watch(bestEverStreakProvider);
    final rate = ref.watch(last30DaysCompletionRateProvider);
    final pct = (rate * 100).round();

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Iconsax.flash,
            value: '$currentStreak',
            label: 'Current Streak',
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _StatCard(
            icon: Iconsax.medal,
            value: '$bestEver',
            label: 'Best Ever',
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _StatCard(
            icon: Iconsax.chart,
            value: '$pct%',
            label: 'Completion',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F5EE),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.r, color: const Color(0xFF0F6E56)),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF085041),
              height: 1.1,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: const Color(0xFF0F6E56),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Per-habit breakdown ───────────────────────────────────────────────────────

class _BreakdownSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);

    if (habits.isEmpty) return const SizedBox.shrink();

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habits breakdown',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 12.h),
          ...habits.map(
            (h) => _HabitBreakdownTile(habitId: h.id, key: ValueKey(h.id)),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdownTile extends ConsumerWidget {
  const _HabitBreakdownTile({required this.habitId, super.key});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = ref.watch(habitByIdProvider(habitId));
    if (habit == null) return const SizedBox.shrink();

    final streak = ref.watch(currentStreakProvider(habitId));
    final rate = ref.watch(habitLast30DaysRateProvider(habitId));
    final pct = (rate * 100).round();
    final habitColor = Color(habit.colorValue);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          // Leading icon
          CircleAvatar(
            radius: 18.r,
            backgroundColor: habitColor.withValues(alpha: 0.15),
            child: Icon(
              // ignore: non_const_argument_for_const_parameter
              IconData(habit.iconCodePoint, fontFamily: 'IconsaxPlusLinear', fontPackage: 'iconsax_plus'),
              color: habitColor,
              size: 18.r,
            ),
          ),
          SizedBox(width: 12.w),
          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '$streak day streak · $pct% this month',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          // Flame badge if streak > 6
          if (streak > 6) ...[
            Text(
              '🔥',
              style: TextStyle(fontSize: 16.sp),
            ),
            SizedBox(width: 4.w),
          ],
          // TODO: navigate to per-habit detail
          Icon(
            Iconsax.arrow_right_3,
            size: 16.r,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}

// ── Date range bottom sheet ───────────────────────────────────────────────────

class _RangeSheet extends ConsumerWidget {
  const _RangeSheet();

  static const _options = [
    (7, 'Last 7 days'),
    (30, 'Last 30 days'),
    (90, 'Last 90 days'),
    (-1, 'All time'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(analyticsRangeProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
            child: Row(
              children: [
                Text(
                  'Date range',
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          ..._options.map(
            (opt) => ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              title: Text(
                opt.$2,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: current == opt.$1
                  ? Icon(IconsaxBold.tick_circle,
                      size: 20.r, color: const Color(0xFF1D9E75))
                  : null,
              onTap: () {
                ref.read(analyticsRangeProvider.notifier).state = opt.$1;
                Navigator.of(context).pop();
              },
            ),
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }
}

// ── Shared card wrapper ───────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: child,
    );
  }
}
