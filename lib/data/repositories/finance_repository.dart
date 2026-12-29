import 'dart:math' as math;

import '../../domain/models/expense.dart';

/// Repositório em memória de saldo, gastos e atalhos rápidos (`< 3` cliques).
class FinanceRepository {
  FinanceRepository({
    double initialBalance = 1260.0,
    double initialReferenceBudget = 1650.0,
    DateTime? seedDate,
  }) : _currentBalance = initialBalance,
       _referenceBudget = math.max(initialBalance, initialReferenceBudget) {
    final base = seedDate ?? DateTime(2026, 12, 29);
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        label: 'Café no campus',
        category: 'Alimentação',
        amount: 14.5,
        createdAt: DateTime(base.year, base.month, base.day, 9, 20),
      ),
      Expense(
        id: 'seed-2',
        label: 'Ônibus',
        category: 'Mobilidade',
        amount: 18.0,
        createdAt: DateTime(base.year, base.month, base.day - 1, 18, 10),
      ),
      Expense(
        id: 'seed-3',
        label: 'Farmácia',
        category: 'Saúde',
        amount: 42.9,
        createdAt: DateTime(base.year, base.month, base.day - 2, 14, 40),
      ),
    ]);
  }

  static const List<QuickExpensePreset> defaultPresets = [
    QuickExpensePreset(
      label: 'Café / lanche',
      category: 'Alimentação',
      amount: 15.0,
    ),
    QuickExpensePreset(
      label: 'Transporte',
      category: 'Mobilidade',
      amount: 22.0,
    ),
    QuickExpensePreset(label: 'Almoço', category: 'Alimentação', amount: 38.0),
    QuickExpensePreset(label: 'Mercado', category: 'Casa', amount: 65.0),
  ];

  double _currentBalance;
  double _referenceBudget;
  int _nextId = 1;
  String? _lastAddedExpenseId;
  final List<Expense> _expenses = [];

  double get currentBalance => _currentBalance;
  double get referenceBudget => _referenceBudget;
  String? get lastAddedExpenseId => _lastAddedExpenseId;
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<QuickExpensePreset> get presets => defaultPresets;

  double get totalListedExpenses =>
      _expenses.fold<double>(0.0, (sum, item) => sum + item.amount);

  void updateBalance(double newBalance) {
    final sanitized = math.max(
      0.0,
      double.parse(newBalance.toStringAsFixed(2)),
    );
    _currentBalance = sanitized;
    if (sanitized > _referenceBudget) {
      _referenceBudget = sanitized;
    }
  }

  Expense addExpense({
    required String label,
    required String category,
    required double amount,
    DateTime? createdAt,
  }) {
    final cleanAmount = double.parse(amount.toStringAsFixed(2));
    final expense = Expense(
      id: 'exp-${_nextId++}',
      label: label.trim().isEmpty ? 'Gasto avulso' : label.trim(),
      category: category,
      amount: cleanAmount,
      createdAt: createdAt ?? DateTime.now(),
    );
    _currentBalance = math.max(
      0.0,
      double.parse((_currentBalance - cleanAmount).toStringAsFixed(2)),
    );
    _expenses.insert(0, expense);
    _lastAddedExpenseId = expense.id;
    return expense;
  }

  Expense? undoExpense(String expenseId) {
    final index = _expenses.indexWhere((e) => e.id == expenseId);
    if (index == -1) return null;
    final removed = _expenses.removeAt(index);
    _currentBalance = double.parse(
      (_currentBalance + removed.amount).toStringAsFixed(2),
    );
    if (_lastAddedExpenseId == expenseId) {
      _lastAddedExpenseId = _expenses.isNotEmpty ? _expenses.first.id : null;
    }
    return removed;
  }
}
