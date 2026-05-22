import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../providers/tracking_providers.dart';

class HeatmapWidget extends ConsumerWidget {
  const HeatmapWidget({super.key});

  static const _c0 = Color(0xFFE1F5EE); // 0%
  static const _c1 = Color(0xFF9FE1CB); // 1–49%
  static const _c2 = Color(0xFF1D9E75); // 50–79%
  static const _c3 = Color(0xFF085041); // 80–100%
  static const _border = Color(0xFF085041);

  static Color _colorFor(double ratio) {
    if (ratio <= 0.0) return _c0;
    if (ratio < 0.5) return _c1;
    if (ratio < 0.8) return _c2;
    return _c3;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(analyticsRangeProvider);
    final statsMap = ref.watch(lastNDaysProvider(days)).valueOrNull ?? {};
    if (statsMap.isEmpty) return const SizedBox.shrink();

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final sortedDays = statsMap.keys.toList()..sort();
    final fmt = DateFormat('MMM d');
    final cellSize = (MediaQuery.sizeOf(context).width - 32.w) / 7;
    final gap = 5.r;

    final title = days < 0
        ? 'All time'
        : days == 7
            ? 'Last 7 days'
            : days == 30
                ? 'Last 30 days'
                : 'Last $days days';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 12.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            childAspectRatio: 1,
          ),
          itemCount: sortedDays.length,
          itemBuilder: (context, i) {
            final day = sortedDays[i];
            final stat = statsMap[day]!;
            final isToday = day == today;
            final color = _colorFor(stat.ratio);

            return Tooltip(
              message: '${fmt.format(day)}  ${stat.completed}/${stat.total} habits',
              triggerMode: TooltipTriggerMode.tap,
              child: Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4.r),
                  border: isToday
                      ? Border.all(color: _border, width: 2)
                      : null,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
