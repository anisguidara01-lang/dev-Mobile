import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/budgets/domain/budget_repository.dart';
import '../features/categories/domain/category.dart';
import '../features/transactions/domain/transaction.dart';
import 'providers.dart';

final transactionsProvider = FutureProvider<List<ExpenseTransaction>>((ref) => ref.watch(transactionRepositoryProvider).getAll());
final categoriesProvider = FutureProvider<List<ExpenseCategory>>((ref) => ref.watch(categoryRepositoryProvider).getAll());
final budgetsProvider = FutureProvider((ref) => ref.watch(budgetRepositoryProvider).getForMonth(DateTime.now()));

final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final all = await repo.getAll();
  final now = DateTime.now();
  final monthItems = all.where((t) => t.date.year == now.year && t.date.month == now.month).toList();
  int sum(Iterable<ExpenseTransaction> list) => list.fold(0, (total, t) => total + t.amountMilli);
  final income = sum(monthItems.where((t) => t.type == TransactionType.income));
  final expenses = sum(monthItems.where((t) => t.type == TransactionType.expense));
  final Map<String, int> byCategory = {};
  for (final t in monthItems.where((t) => t.type == TransactionType.expense)) {
    byCategory.update(t.categoryId, (value) => value + t.amountMilli, ifAbsent: () => t.amountMilli);
  }
  final sixMonths = List<int>.generate(6, (i) {
    final month = DateTime(now.year, now.month - 5 + i);
    return sum(all.where((t) => t.date.year == month.year && t.date.month == month.month && t.type == TransactionType.expense));
  });
  return DashboardData(income: income, expenses: expenses, balance: income-expenses, categorySpending: byCategory,
    sixMonthSpending: sixMonths, recent: monthItems.take(5).toList());
});

class DashboardData {
  const DashboardData({required this.income, required this.expenses, required this.balance, required this.categorySpending, required this.sixMonthSpending, required this.recent});
  final int income, expenses, balance;
  final Map<String,int> categorySpending;
  final List<int> sixMonthSpending;
  final List<ExpenseTransaction> recent;
}
