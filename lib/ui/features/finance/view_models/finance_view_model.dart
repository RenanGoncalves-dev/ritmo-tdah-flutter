import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/finance_repository.dart';
import '../../../../domain/models/calendar_holiday.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/use_cases/calculate_monthly_budget_use_case.dart';
import '../../../core/state/calendar_context_view_model.dart';

class FinanceViewModel extends ChangeNotifier {
  FinanceViewModel({
    required this._financeRepository,
    required this._calendarContext,
    required this._budgetUseCase,
  }) {
    _calendarContext.addListener(_onContextChanged);
  }

  final FinanceRepository _financeRepository;
  final CalendarContextViewModel _calendarContext;
  final CalculateMonthlyBudgetUseCase _budgetUseCase;

  QuotaDivisorMode _divisorMode = QuotaDivisorMode.workingDays;
  MonthScope _scope = MonthScope.remainingFromToday;

  QuotaDivisorMode get divisorMode => _divisorMode;
  MonthScope get scope => _scope;
  DateTime get today => _calendarContext.today;
  bool get isCurrentMonth => _calendarContext.isCurrentMonth;
  List<QuickExpensePreset> get presets => _financeRepository.presets;
  List<Expense> get expenses => _financeRepository.expenses;
  String? get lastAddedExpenseId => _financeRepository.lastAddedExpenseId;
  double get totalListedExpenses => _financeRepository.totalListedExpenses;

  MonthlyBudgetSnapshot get snapshot {
    final effectiveScope = _calendarContext.isCurrentMonth
        ? _scope
        : MonthScope.fullMonth;
    final summary = _calendarContext.summarizeSelectedMonth(
      scope: effectiveScope,
    );
    return _budgetUseCase.execute(
      currentBalance: _financeRepository.currentBalance,
      referenceBudget: _financeRepository.referenceBudget,
      summary: summary,
      divisorMode: _divisorMode,
      scope: effectiveScope,
    );
  }

  void toggleDivisorMode() {
    _divisorMode = _divisorMode == QuotaDivisorMode.workingDays
        ? QuotaDivisorMode.calendarDays
        : QuotaDivisorMode.workingDays;
    notifyListeners();
  }

  void toggleScope() {
    _scope = _scope == MonthScope.remainingFromToday
        ? MonthScope.fullMonth
        : MonthScope.remainingFromToday;
    notifyListeners();
  }

  void updateBalance(double value) {
    _financeRepository.updateBalance(value);
    notifyListeners();
  }

  Expense logExpense({
    required String label,
    required String category,
    required double amount,
  }) {
    final expense = _financeRepository.addExpense(
      label: label,
      category: category,
      amount: amount,
      createdAt: _calendarContext.today.add(
        Duration(hours: DateTime.now().hour, minutes: DateTime.now().minute),
      ),
    );
    notifyListeners();
    return expense;
  }

  Expense? undoExpense(String expenseId) {
    final removed = _financeRepository.undoExpense(expenseId);
    if (removed != null) notifyListeners();
    return removed;
  }

  void _onContextChanged() => notifyListeners();

  @override
  void dispose() {
    _calendarContext.removeListener(_onContextChanged);
    super.dispose();
  }
}
