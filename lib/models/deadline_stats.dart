import 'package:duevia/models/deadline.dart';

class CategoryCount {
  const CategoryCount({required this.category, required this.count});

  final String category;
  final int count;
}

class DeadlineDashboardStats {
  const DeadlineDashboardStats({
    required this.total,
    required this.completed,
    required this.upcoming,
    required this.dueSoon,
    required this.overdue,
    required this.categoryCounts,
  });

  factory DeadlineDashboardStats.fromDeadlines(
    List<Deadline> deadlines, {
    required DateTime now,
  }) {
    var completed = 0;
    var upcoming = 0;
    var dueSoon = 0;
    var overdue = 0;
    final categoryMap = <String, int>{};

    for (final deadline in deadlines) {
      switch (deadline.statusAt(now)) {
        case DeadlineStatus.completed:
          completed++;
        case DeadlineStatus.upcoming:
          upcoming++;
        case DeadlineStatus.dueSoon:
          dueSoon++;
        case DeadlineStatus.overdue:
          overdue++;
      }
      categoryMap[deadline.category] =
          (categoryMap[deadline.category] ?? 0) + 1;
    }

    final categories =
        categoryMap.entries
            .map(
              (entry) => CategoryCount(category: entry.key, count: entry.value),
            )
            .toList()
          ..sort((a, b) {
            final countCompare = b.count.compareTo(a.count);
            return countCompare != 0
                ? countCompare
                : a.category.compareTo(b.category);
          });

    return DeadlineDashboardStats(
      total: deadlines.length,
      completed: completed,
      upcoming: upcoming,
      dueSoon: dueSoon,
      overdue: overdue,
      categoryCounts: categories,
    );
  }

  final int total;
  final int completed;
  final int upcoming;
  final int dueSoon;
  final int overdue;
  final List<CategoryCount> categoryCounts;

  double get completionRate => total == 0 ? 0 : completed / total;
  double get upcomingRate => total == 0 ? 0 : upcoming / total;
  double get dueSoonRate => total == 0 ? 0 : dueSoon / total;
  double get overdueRate => total == 0 ? 0 : overdue / total;

  int get completionPercent => (completionRate * 100).round();
}
