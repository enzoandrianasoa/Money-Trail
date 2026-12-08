import 'dart:math' as math;

/// Minimal expense entry needed to compute remaining budget for a cycle.
class CycleExpense {
  const CycleExpense({
    required this.date,
    required this.amountMga,
  });

  final DateTime date;
  final int amountMga;
}

/// Snapshot of the student's remaining budget ("Reste à vivre") in integer MGA.
class RemainingBudgetSummary {
  const RemainingBudgetSummary({
    required this.availableBudgetMga,
    required this.dailyQuotaMga,
    required this.spentTodayMga,
    required this.dailyRemainingMga,
    required this.weeklyRemainingMga,
    required this.monthlyRemainingMga,
    required this.dailyProgress,
  });

  final int availableBudgetMga;
  final int dailyQuotaMga;
  final int spentTodayMga;
  final int dailyRemainingMga;
  final int weeklyRemainingMga;
  final int monthlyRemainingMga;

  /// Ratio in [0.0, 1.0] representing today's spending against today's morning quota.
  final double dailyProgress;
}

/// Computes Approach B "Reste à vivre" for the current calendar month cycle.
class RemainingBudgetCalculator {
  const RemainingBudgetCalculator();

  RemainingBudgetSummary calculate({
    required DateTime today,
    required int budgetMga,
    required int activeFixedChargesMga,
    required List<CycleExpense> expenses,
  }) {
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final remainingDaysInMonth = daysInMonth - today.day + 1;
    final daysLeftInIsoWeek = DateTime.sunday - today.weekday + 1;
    final remainingDaysInWeekInCycle = math.min(daysLeftInIsoWeek, remainingDaysInMonth);

    final availableBudgetMga = budgetMga - activeFixedChargesMga;

    var spentBeforeTodayMga = 0;
    var spentTodayMga = 0;
    for (final expense in expenses) {
      if (expense.date.year != today.year || expense.date.month != today.month) {
        continue;
      }
      if (expense.date.day < today.day) {
        spentBeforeTodayMga += expense.amountMga;
      } else if (expense.date.day == today.day) {
        spentTodayMga += expense.amountMga;
      }
    }

    final dailyQuotaMga =
        ((availableBudgetMga - spentBeforeTodayMga) / remainingDaysInMonth).floor();
    final dailyRemainingMga = dailyQuotaMga - spentTodayMga;
    final monthlyRemainingMga = availableBudgetMga - (spentBeforeTodayMga + spentTodayMga);
    final weeklyRemainingMga = remainingDaysInWeekInCycle == remainingDaysInMonth
        ? monthlyRemainingMga
        : dailyQuotaMga * remainingDaysInWeekInCycle - spentTodayMga;

    final double dailyProgress;
    if (dailyQuotaMga <= 0) {
      dailyProgress = (dailyQuotaMga < 0 || spentTodayMga > 0) ? 1.0 : 0.0;
    } else {
      dailyProgress = (spentTodayMga / dailyQuotaMga).clamp(0.0, 1.0).toDouble();
    }

    return RemainingBudgetSummary(
      availableBudgetMga: availableBudgetMga,
      dailyQuotaMga: dailyQuotaMga,
      spentTodayMga: spentTodayMga,
      dailyRemainingMga: dailyRemainingMga,
      weeklyRemainingMga: weeklyRemainingMga,
      monthlyRemainingMga: monthlyRemainingMga,
      dailyProgress: dailyProgress,
    );
  }
}
