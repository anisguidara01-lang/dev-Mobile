import 'transaction.dart';

abstract interface class TransactionRepository {
  Future<List<ExpenseTransaction>> getAll({String? query, DateTime? from, DateTime? to, String? categoryId, TransactionType? type});
  Future<void> save(ExpenseTransaction transaction);
  Future<void> delete(String id);
}
