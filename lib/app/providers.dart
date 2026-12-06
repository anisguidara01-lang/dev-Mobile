import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../features/budgets/data/sqlite_budget_repository.dart';
import '../features/budgets/domain/budget_repository.dart';
import '../features/categories/data/sqlite_category_repository.dart';
import '../features/categories/domain/category_repository.dart';
import '../features/transactions/data/app_database.dart';
import '../features/transactions/data/sqlite_transaction_repository.dart';
import '../features/transactions/domain/transaction_repository.dart';

final databaseProvider = Provider<MasroufDatabase>((ref) {
  final db = MasroufDatabase();
  ref.onDispose(db.close);
  return db;
});
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) => SqliteTransactionRepository(ref.watch(databaseProvider)));
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) => SqliteCategoryRepository(ref.watch(databaseProvider)));
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) => SqliteBudgetRepository(ref.watch(databaseProvider)));
final preferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('Override at app startup.'));
final uuidProvider = Provider<Uuid>((ref) => const Uuid());
