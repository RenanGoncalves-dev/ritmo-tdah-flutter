import '../models/calendar_holiday.dart';

class MonthlyBudgetSnapshot {
  const MonthlyBudgetSnapshot({
    required this.summary,
    required this.currentBalance,
    required this.referenceBudget,
    required this.divisorMode,
    required this.scope,
    required this.dailySafeToSpend,
    required this.divisorUsed,
    required this.progressFraction,
  });

  final MonthlyWorkdaySummary summary;
  final double currentBalance;
  final double referenceBudget;
  final QuotaDivisorMode divisorMode;
  final MonthScope scope;
  final double dailySafeToSpend;
  final int divisorUsed;
  final double progressFraction;
}

/// Caso de uso puro que divide o saldo mensal pelos dias úteis ou corridos.
class CalculateMonthlyBudgetUseCase {
  const CalculateMonthlyBudgetUseCase();

  MonthlyBudgetSnapshot execute({
    required double currentBalance,
    required double referenceBudget,
    required MonthlyWorkdaySummary summary,
    required QuotaDivisorMode divisorMode,
    required MonthScope scope,
  }) {
    final divisor = divisorMode == QuotaDivisorMode.workingDays
        ? summary.effectiveWorkingDays
        : summary.calendarDays;
    final safeDaily = currentBalance / divisor;
    final progress = referenceBudget <= 0
        ? 0.0
        : (currentBalance / referenceBudget).clamp(0.03, 1.0);

    return MonthlyBudgetSnapshot(
      summary: summary,
      currentBalance: currentBalance,
      referenceBudget: referenceBudget,
      divisorMode: divisorMode,
      scope: scope,
      dailySafeToSpend: safeDaily,
      divisorUsed: divisor,
      progressFraction: progress,
    );
  }
}
