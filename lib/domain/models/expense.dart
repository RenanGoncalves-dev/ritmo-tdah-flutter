class Expense {
  const Expense({
    required this.id,
    required this.label,
    required this.category,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String label;
  final String category;
  final double amount;
  final DateTime createdAt;
}

class QuickExpensePreset {
  const QuickExpensePreset({
    required this.label,
    required this.category,
    required this.amount,
  });

  final String label;
  final String category;
  final double amount;
}
