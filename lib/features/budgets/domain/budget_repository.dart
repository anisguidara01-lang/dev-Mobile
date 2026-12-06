import 'budget.dart';

abstract interface class BudgetRepository {
  Future<List<({CategoryBudget budget, String categoryName, int spentMilli})>> getForMonth(DateTime month);
  Future<void> save(CategoryBudget budget);
}
