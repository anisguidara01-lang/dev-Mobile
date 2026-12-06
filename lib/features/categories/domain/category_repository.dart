import 'category.dart';

abstract interface class CategoryRepository {
  Future<List<ExpenseCategory>> getAll();
  Future<void> save(ExpenseCategory category);
  Future<void> delete(String id);
}
