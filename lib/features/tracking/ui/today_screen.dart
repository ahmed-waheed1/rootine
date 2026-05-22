import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../features/onboarding/ui/onboarding_illustration_1.dart';
import '../../../providers/habit_providers.dart';
import '../../../providers/tracking_providers.dart';
import '../../../shared/icons/iconsax.dart';
import 'habit_tile.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final completedIds = ref.watch(todayCompletedIdsProvider);

    final doneCount = habits.where((h) => completedIds.contains(h.id)).length;
    final total = habits.length;
    final ratio = total == 0 ? 0.0 : doneCount / total;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16.w,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Rootine',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800,
                fontSize: 22.sp,
                letterSpacing: -0.5,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Text(
              DateFormat('EEEE, MMMM d').format(DateTime.now()),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha:0.55),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.goNamed('settings'),
            icon: const Icon(Iconsax.setting_2),
            tooltip: 'Settings',
          ),
          SizedBox(width: 4.w),
        ],
      ),
      body: habits.isEmpty
          ? const _EmptyState()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SummaryHeader(
                  done: doneCount,
                  total: total,
                  ratio: ratio,
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.only(
                      top: 8.h,
                      bottom: 96.h, // FAB clearance
                    ),
                    itemCount: habits.length,
                    itemBuilder: (ctx, i) {
                      final habit = habits[i];
                      return HabitTile(
                        key: ValueKey(habit.id),
                        habit: habit,
                        isCompleted: completedIds.contains(habit.id),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed('addHabit'),
        tooltip: 'Add habit',
        child: const Icon(Iconsax.add_circle),
      ),
    );
  }
}

// ── Summary header ────────────────────────────────────────────────────────────

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.done,
    required this.total,
    required this.ratio,
  });

  final int done;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (ratio * 100).round();

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatChip(label: '$done / $total done today'),
              SizedBox(width: 8.w),
              _StatChip(label: '$pct% completion'),
            ],
          ),
          SizedBox(height: 10.h),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 6.h,
            color: const Color(0xFF1D9E75),
            backgroundColor: const Color(0xFFE1F5EE),
            borderRadius: BorderRadius.circular(3.r),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1A2433)
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 160.h, child: const OnboardingIllustration1()),
            SizedBox(height: 16.h),
            Text(
              'No habits for today',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha:0.55),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Start building your routine one habit at a time.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha:0.4),
              ),
            ),
            SizedBox(height: 28.h),
            FilledButton(
              onPressed: () => context.pushNamed('addHabit'),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: const Text('Add your first habit →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
