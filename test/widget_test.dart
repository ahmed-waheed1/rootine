import 'package:flutter_test/flutter_test.dart';
import 'package:rootine/features/tracking/domain/streak_calculator.dart';

void main() {
  group('StreakCalculator', () {
    final now = DateTime.now();

    DateTime day(int offset) => DateTime.utc(
          now.year,
          now.month,
          now.day,
        ).add(Duration(days: offset));

    test('empty list returns 0', () {
      expect(StreakCalculator.currentStreak([]), 0);
      expect(StreakCalculator.longestStreak([]), 0);
    });

    test('single completion today returns 1', () {
      expect(StreakCalculator.currentStreak([day(0)]), 1);
    });

    test('yesterday returns 1 (grace period)', () {
      expect(StreakCalculator.currentStreak([day(-1)]), 1);
    });

    test('two days ago returns 0 (broken streak)', () {
      expect(StreakCalculator.currentStreak([day(-2)]), 0);
    });

    test('consecutive days including today', () {
      expect(StreakCalculator.currentStreak([day(0), day(-1), day(-2), day(-3)]), 4);
    });

    test('gap in streak resets count', () {
      expect(StreakCalculator.currentStreak([day(0), day(-1), day(-3)]), 2);
    });

    test('longest streak across a gap', () {
      final dates = [
        day(-10), day(-9), day(-8),
        day(-5), day(-4), day(-3), day(-2), day(-1), day(0),
      ];
      expect(StreakCalculator.longestStreak(dates), 6);
    });

    test('deduplicates repeated dates', () {
      expect(StreakCalculator.currentStreak([day(0), day(0), day(-1)]), 2);
    });
  });
}
