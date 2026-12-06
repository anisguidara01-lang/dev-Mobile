class CategoryBudget {
  const CategoryBudget({required this.id, required this.categoryId, required this.month, required this.limitMilli});

  final String id;
  final String categoryId;
  final DateTime month;
  final int limitMilli;
}

class BudgetProgress {
  const BudgetProgress({required this.spentMilli, required this.limitMilli});

  final int spentMilli;
  final int limitMilli;
  double get ratio => limitMilli <= 0 ? 0 : spentMilli / limitMilli;
  bool get warning80 => ratio >= 0.8 && ratio < 1;
  bool get exceeded => ratio >= 1;
}
