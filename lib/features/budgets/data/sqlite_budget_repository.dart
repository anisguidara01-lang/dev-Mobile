import 'package:drift/drift.dart';
import '../domain/budget.dart';
import '../domain/budget_repository.dart';
import '../../transactions/data/app_database.dart';

class SqliteBudgetRepository implements BudgetRepository {
  const SqliteBudgetRepository(this.db);
  final MasroufDatabase db;

  @override
  Future<List<({CategoryBudget budget, String categoryName, int spentMilli})>> getForMonth(DateTime month) async {
    final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    final rows = await db.customSelect('''SELECT b.*, c.name,
      COALESCE(SUM(CASE WHEN t.type='expense' THEN t.amount_milli ELSE 0 END),0) AS spent
      FROM budgets b JOIN categories c ON c.id=b.category_id
      LEFT JOIN transactions t ON t.category_id=b.category_id
      AND strftime('%Y-%m', t.date_millis / 1000, 'unixepoch')=b.month_key
      WHERE b.month_key=? GROUP BY b.id ORDER BY c.name''', variables: [Variable<String>(key)]).get();
    return rows.map((r) => (
      budget: CategoryBudget(id: r.read<String>('id'), categoryId: r.read<String>('category_id'), month: month, limitMilli: r.read<int>('limit_milli')),
      categoryName: r.read<String>('name'), spentMilli: r.read<int>('spent'),
    )).toList(growable: false);
  }

  @override
  Future<void> save(CategoryBudget b) {
    final key = '${b.month.year}-${b.month.month.toString().padLeft(2, '0')}';
    return db.customStatement('''INSERT INTO budgets(id,category_id,month_key,limit_milli) VALUES(?,?,?,?)
      ON CONFLICT(category_id,month_key) DO UPDATE SET limit_milli=excluded.limit_milli''', [b.id,b.categoryId,key,b.limitMilli]);
  }
}
