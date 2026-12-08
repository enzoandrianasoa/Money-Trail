import 'package:flutter_test/flutter_test.dart';
import 'package:gestiondepense/features/budget/domain/remaining_budget_calculator.dart';

void main() {
  const calculator = RemainingBudgetCalculator();

  test('1st day of a 30-day month divides budget evenly across 30 days', () {
    // 2026-06-01 is a Monday; June has 30 days.
    final summary = calculator.calculate(
      today: DateTime(2026, 6, 1, 10, 30),
      budgetMga: 300000,
      activeFixedChargesMga: 0,
      expenses: const [],
    );

    expect(summary.availableBudgetMga, 300000);
    expect(summary.dailyQuotaMga, 10000);
    expect(summary.spentTodayMga, 0);
    expect(summary.dailyRemainingMga, 10000);
    expect(summary.weeklyRemainingMga, 70000);
    expect(summary.monthlyRemainingMga, 300000);
    expect(summary.dailyProgress, 0.0);
  });

  test('last day of the month aligns daily, weekly, and monthly remaining', () {
    // 2026-06-30 is a Tuesday, last day of June.
    final summary = calculator.calculate(
      today: DateTime(2026, 6, 30),
      budgetMga: 300000,
      activeFixedChargesMga: 50000,
      expenses: [
        CycleExpense(date: DateTime(2026, 6, 10), amountMga: 200000),
        CycleExpense(date: DateTime(2026, 6, 30), amountMga: 15000),
      ],
    );

    expect(summary.availableBudgetMga, 250000);
    expect(summary.dailyQuotaMga, 50000);
    expect(summary.spentTodayMga, 15000);
    expect(summary.dailyRemainingMga, 35000);
    expect(summary.weeklyRemainingMga, 35000);
    expect(summary.monthlyRemainingMga, 35000);
    expect(summary.dailyProgress, closeTo(0.3, 1e-9));
  });

  test('handles 28, 29, 30, and 31 day months accurately', () {
    final febNonLeap = calculator.calculate(
      today: DateTime(2026, 2, 1),
      budgetMga: 280000,
      activeFixedChargesMga: 0,
      expenses: const [],
    );
    expect(febNonLeap.dailyQuotaMga, 10000);

    final febLeap = calculator.calculate(
      today: DateTime(2024, 2, 1),
      budgetMga: 290000,
      activeFixedChargesMga: 0,
      expenses: const [],
    );
    expect(febLeap.dailyQuotaMga, 10000);

    final thirtyOneDays = calculator.calculate(
      today: DateTime(2026, 7, 1),
      budgetMga: 310000,
      activeFixedChargesMga: 0,
      expenses: const [],
    );
    expect(thirtyOneDays.dailyQuotaMga, 10000);
  });

  test('Approach B: prior expenses adjust morning quota; today expenses reduce daily remaining only', () {
    // 2026-06-15 is Monday (7 days left in week, 16 days left in June).
    final summary = calculator.calculate(
      today: DateTime(2026, 6, 15),
      budgetMga: 300000,
      activeFixedChargesMga: 100000, // available = 200000
      expenses: [
        // Previous month should be ignored
        CycleExpense(date: DateTime(2026, 5, 31), amountMga: 90000),
        // Prior days in current cycle: 40000 -> remaining before today = 160000
        CycleExpense(date: DateTime(2026, 6, 2), amountMga: 25000),
        CycleExpense(date: DateTime(2026, 6, 14), amountMga: 15000),
        // Today: 2500
        CycleExpense(date: DateTime(2026, 6, 15, 8, 0), amountMga: 2500),
      ],
    );

    // 160000 / 16 days = 10000
    expect(summary.dailyQuotaMga, 10000);
    expect(summary.spentTodayMga, 2500);
    expect(summary.dailyRemainingMga, 7500);
    expect(summary.weeklyRemainingMga, 7 * 10000 - 2500);
    expect(summary.monthlyRemainingMga, 157500);
    expect(summary.dailyProgress, closeTo(0.25, 1e-9));
  });

  test('negative overshoot when expenses or fixed charges exceed budget', () {
    final summary = calculator.calculate(
      today: DateTime(2026, 6, 10), // Wednesday -> 5 days left in week, 21 days left in month
      budgetMga: 100000,
      activeFixedChargesMga: 120000, // available = -20000
      expenses: [
        CycleExpense(date: DateTime(2026, 6, 9), amountMga: 1000), // -21000 / 21 = -1000
        CycleExpense(date: DateTime(2026, 6, 10), amountMga: 500),
      ],
    );

    expect(summary.availableBudgetMga, -20000);
    expect(summary.dailyQuotaMga, -1000);
    expect(summary.dailyRemainingMga, -1500);
    expect(summary.monthlyRemainingMga, -21500);
    expect(summary.dailyProgress, 1.0);
  });

  test('final week of month matches monthly remaining even with floor rounding remainder', () {
    // 2026-06-29 is Monday, 2 days left in June (29 and 30) and 2 days left in week.
    final summary = calculator.calculate(
      today: DateTime(2026, 6, 29),
      budgetMga: 10001,
      activeFixedChargesMga: 0,
      expenses: const [],
    );

    expect(summary.dailyQuotaMga, 5000);
    expect(summary.weeklyRemainingMga, 10001);
    expect(summary.monthlyRemainingMga, 10001);
  });
}
