import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../features/onboarding/ui/onboarding_illustration_1.dart';
import '../../../providers/habit_providers.dart';
import '../../../providers/tracking_providers.dart';
import '../../../shared/icons/iconsax.dart';
import 'manage_habit_tile.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _initialized = true);
    });
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  void _openSortSheet() => showModalBottomSheet<void>(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (_) => const _SortSheet(),
      );

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final sortOrder = ref.watch(sortOrderProvider);

    // Collect streaks reactively so streak-based sorts stay live.
    final streaks = {
      for (final h in habits) h.id: ref.watch(currentStreakProvider(h.id))
    };

    final sorted = [...habits];
    switch (sortOrder) {
      case HabitSortOrder.dateCreated:
        break;
      case HabitSortOrder.nameAsc:
        sorted.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case HabitSortOrder.nameDesc:
        sorted.sort(
            (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
      case HabitSortOrder.streakHigh:
        sorted.sort((a, b) =>
            (streaks[b.id] ?? 0).compareTo(streaks[a.id] ?? 0));
      case HabitSortOrder.streakLow:
        sorted.sort((a, b) =>
            (streaks[a.id] ?? 0).compareTo(streaks[b.id] ?? 0));
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'My Habits',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22.sp),
        ),
        actions: [
          IconButton(
            onPressed: _openSortSheet,
            icon: const Icon(Iconsax.sort),
            tooltip: 'Sort',
          ),
          SizedBox(width: 4.w),
        ],
      ),
      body: !_initialized
          ? _ShimmerList(animation: _shimmer)
          : sorted.isEmpty
              ? const _EmptyState()
              : _HabitList(habits: sorted),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed('addHabit'),
        tooltip: 'Add habit',
        child: const Icon(Iconsax.add_circle),
      ),
    );
  }
}

// ── Habit list with section header ────────────────────────────────────────────

class _HabitList extends StatelessWidget {
  const _HabitList({required this.habits});

  final List habits;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 96.h),
      itemCount: habits.length + 1, // +1 for section header
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            child: Text(
              'ACTIVE HABITS (${habits.length})',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF9E9E9E),
                letterSpacing: 0.8,
              ),
            ),
          );
        }
        return ManageHabitTile(habit: habits[i - 1]);
      },
    );
  }
}

// ── Sort bottom sheet ─────────────────────────────────────────────────────────

class _SortSheet extends ConsumerWidget {
  const _SortSheet();

  static const _options = [
    (HabitSortOrder.dateCreated, 'Date created'),
    (HabitSortOrder.nameAsc, 'Name A → Z'),
    (HabitSortOrder.nameDesc, 'Name Z → A'),
    (HabitSortOrder.streakHigh, 'Streak ↑ high'),
    (HabitSortOrder.streakLow, 'Streak ↓ low'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(sortOrderProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
            child: Row(
              children: [
                Text(
                  'Sort habits',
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
                ref.read(sortOrderProvider.notifier).state = opt.$1;
                Hive.box('settings').put('habit_sort', opt.$1.index);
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

// ── Shimmer placeholder list ──────────────────────────────────────────────────

class _ShimmerList extends StatelessWidget {
  const _ShimmerList({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: 4,
      itemBuilder: (context, i) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Opacity(
          opacity: 0.3 + animation.value * 0.4,
          child: _ShimmerTile(),
        ),
      ),
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  // ignore: unused_element
  const _ShimmerTile();

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Container(
        height: 76.h,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: base,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 14.h,
                    width: 160.w,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(7.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    height: 11.h,
                    width: 100.w,
                    decoration: BoxDecoration(
                      color: base,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              height: 26.h,
              width: 64.w,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
          ],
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
              'No habits yet',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.55),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Tap + to add your first habit',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.4),
              ),
            ),
            SizedBox(height: 28.h),
            FilledButton(
              onPressed: () => context.pushNamed('addHabit'),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
