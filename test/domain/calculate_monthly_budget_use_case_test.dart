import 'package:flutter_test/flutter_test.dart';
import 'package:ritmo/data/repositories/finance_repository.dart';
import 'package:ritmo/data/services/brazil_school_calendar_service.dart';
import 'package:ritmo/domain/models/brazil_region.dart';
import 'package:ritmo/domain/models/calendar_holiday.dart';
import 'package:ritmo/domain/use_cases/calculate_monthly_budget_use_case.dart';

void main() {
  final calendarService = BrazilSchoolCalendarService();
  final useCase = CalculateMonthlyBudgetUseCase();

  group('CalculateMonthlyBudgetUseCase', () {
    test('divides balance by working days or calendar days', () {
      final summary = calendarService.summarizeMonth(
        year: 2026,
        month: 12,
        startDay: 29,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );

      final workingQuota = useCase.execute(
        currentBalance: 1260.0,
        referenceBudget: 1650.0,
        summary: summary,
        divisorMode: QuotaDivisorMode.workingDays,
        scope: MonthScope.remainingFromToday,
      );
      expect(workingQuota.divisorUsed, equals(2));
      expect(workingQuota.dailySafeToSpend, equals(630.0));

      final calendarQuota = useCase.execute(
        currentBalance: 1260.0,
        referenceBudget: 1650.0,
        summary: summary,
        divisorMode: QuotaDivisorMode.calendarDays,
        scope: MonthScope.remainingFromToday,
      );
      expect(calendarQuota.divisorUsed, equals(3));
      expect(calendarQuota.dailySafeToSpend, equals(420.0));
    });

    test(
      'clamps divisor to 1 when zero working days remain (no division by zero)',
      () {
        // 31 Dec 2026 is Véspera de Ano Novo (school holiday), so raw working days = 0
        final summary = calendarService.summarizeMonth(
          year: 2026,
          month: 12,
          startDay: 31,
          region: BrazilRegion.nordeste,
          network: SchoolNetwork.federal,
        );
        expect(summary.workingDaysRaw, equals(0));

        final quota = useCase.execute(
          currentBalance: 350.0,
          referenceBudget: 1000.0,
          summary: summary,
          divisorMode: QuotaDivisorMode.workingDays,
          scope: MonthScope.remainingFromToday,
        );
        expect(quota.divisorUsed, equals(1));
        expect(quota.dailySafeToSpend.isFinite, isTrue);
        expect(quota.dailySafeToSpend, equals(350.0));
      },
    );

    test('full month scope uses entire month working days', () {
      final summary = calendarService.summarizeMonth(
        year: 2026,
        month: 12,
        startDay: 1,
        region: BrazilRegion.nordeste,
        network: SchoolNetwork.federal,
      );
      final quota = useCase.execute(
        currentBalance: 1000.0,
        referenceBudget: 1000.0,
        summary: summary,
        divisorMode: QuotaDivisorMode.workingDays,
        scope: MonthScope.fullMonth,
      );
      expect(quota.divisorUsed, equals(20));
      expect(quota.dailySafeToSpend, equals(50.0));
    });
  });

  group('FinanceRepository', () {
    test('deducts expense and restores exact balance on undo', () {
      final repo = FinanceRepository(initialBalance: 1260.0);

      final added = repo.addExpense(
        label: 'Café / lanche',
        category: 'Alimentação',
        amount: 15.0,
        createdAt: DateTime(2026, 12, 29, 10, 0),
      );
      expect(repo.currentBalance, equals(1245.0));
      expect(repo.lastAddedExpenseId, equals(added.id));

      final undone = repo.undoExpense(added.id);
      expect(undone, isNotNull);
      expect(repo.currentBalance, equals(1260.0));
      expect(repo.expenses.any((e) => e.id == added.id), isFalse);
    });
  });
}
