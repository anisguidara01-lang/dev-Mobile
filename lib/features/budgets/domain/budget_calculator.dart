import 'budget.dart';

class BudgetCalculator {
  const BudgetCalculator();

  BudgetProgress calculate({required int spentMilli, required int limitMilli}) {
    if (spentMilli < 0 || limitMilli < 0) {
      throw ArgumentError('Amounts cannot be negative.');
    }
    return BudgetProgress(spentMilli: spentMilli, limitMilli: limitMilli);
  }
}
