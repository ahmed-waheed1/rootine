import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../providers/tracking_providers.dart';

class WeeklyBarChart extends ConsumerWidget {
  const WeeklyBarChart({super.key});

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _green = Color(0xFF1D9E75);
  static const _light = Color(0xFFE1F5EE);
  static const _border = Color(0xFF9FE1CB);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(weeklyStatsProvider);
    if (stats.isEmpty) return const SizedBox.shrink();

    final now = DateTime.now();
    final todayIndex = now.weekday - 1; // 0=Mon

    final avgRatio = () {
      final pastStats = stats.sublist(0, todayIndex + 1);
      final scheduled = pastStats.fold(0, (s, d) => s + d.total);
      if (scheduled == 0) return 0.0;
      final completed = pastStats.fold(0, (s, d) => s + d.completed);
      return completed / scheduled;
    }();

    final barGroups = List.generate(7, (i) {
      final stat = stats[i];
      final isFuture = i > todayIndex;
      final isToday = i == todayIndex;
      final hasCompletions = stat.completed > 0;

      final Color barColor;
      final BorderSide borderSide;
      if (isFuture || stat.total == 0) {
        barColor = _light;
        borderSide = BorderSide.none;
      } else if (isToday || hasCompletions) {
        barColor = _green;
        borderSide = BorderSide.none;
      } else {
        barColor = _light;
        borderSide = BorderSide(color: _border, width: 1.5);
      }

      // Ensure a minimum visible bar height for scheduled days
      final toY = stat.total == 0
          ? 0.04
          : (isFuture ? 0.04 : stat.ratio.clamp(0.04, 1.0));

      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: toY,
            color: barColor,
            width: 28.w,
            borderRadius: BorderRadius.circular(6.r),
            borderSide: borderSide,
          ),
        ],
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'This week',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${(avgRatio * 100).round()}% avg',
              style: TextStyle(
                fontSize: 14.sp,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 180.h,
          child: BarChart(
            BarChartData(
              maxY: 1.0,
              barGroups: barGroups,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF085041),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final stat = stats[group.x];
                    if (stat.total == 0) return null;
                    return BarTooltipItem(
                      '${stat.completed}/${stat.total} done',
                      TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28.h,
                    getTitlesWidget: (value, meta) => Padding(
                      padding: EdgeInsets.only(top: 6.h),
                      child: Text(
                        _dayLabels[value.toInt()],
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: value.toInt() == todayIndex
                              ? _green
                              : Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
