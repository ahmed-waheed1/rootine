/// Pure-Dart streak logic — no Flutter or Hive dependencies.
///
/// Grace period: a streak is still alive when the most-recent completion
/// is TODAY or YESTERDAY, preventing midnight drop-offs.
/// All dates must be normalised to UTC midnight before passing in.
class StreakCalculator {
  const StreakCalculator._();

  /// Current streak length (0 if broken).
  static int currentStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;

    final sorted = _dedupeSort(dates, descending: true);

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    // Streak is broken if even the newest completion is older than yesterday.
    if (sorted.first != today && sorted.first != yesterday) return 0;

    int streak = 1;
    for (int i = 1; i < sorted.length; i++) {
      final expected = sorted[i - 1].subtract(const Duration(days: 1));
      if (sorted[i] == expected) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  /// All-time longest streak.
  static int longestStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;

    final sorted = _dedupeSort(dates, descending: false);

    int longest = 1;
    int current = 1;
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i].difference(sorted[i - 1]).inDays == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }
    return longest;
  }

  static List<DateTime> _dedupeSort(
    List<DateTime> dates, {
    required bool descending,
  }) {
    final unique = dates
        .map((d) => DateTime.utc(d.year, d.month, d.day))
        .toSet()
        .toList();
    unique.sort((a, b) => descending ? b.compareTo(a) : a.compareTo(b));
    return unique;
  }
}
