import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/categories/data/sqlite_category_repository.dart';
import 'package:masrouf/features/categories/domain/category.dart';
import 'package:masrouf/features/transactions/data/app_database.dart';
import 'package:masrouf/features/transactions/data/sqlite_transaction_repository.dart';
import 'package:masrouf/features/transactions/domain/transaction.dart';

void main() {
  late MasroufDatabase database;
  late SqliteTransactionRepository repository;

  setUp(() async {
    database = MasroufDatabase(NativeDatabase.memory());
    repository = SqliteTransactionRepository(database);
    await SqliteCategoryRepository(database).save(const ExpenseCategory(id: 'food', name: 'Food', iconCode: 1, colorValue: 2));
  });

  tearDown(() => database.close());

  test('saves and reads an exact TND millime amount', () async {
    final date = DateTime(2026, 6, 2);
    final item = ExpenseTransaction(id: 'tx-1', amountMilli: 12345, type: TransactionType.expense, categoryId: 'food', date: date, note: 'Lunch');
    await repository.save(item);
    final result = await repository.getAll();
    expect(result, hasLength(1));
    expect(result.single.amountMilli, 12345);
    expect(result.single.type, TransactionType.expense);
    expect(result.single.note, 'Lunch');
    expect(result.single.date, date);
  });

  test('filters by text, category, type, and date range', () async {
    await repository.save(ExpenseTransaction(id: 'one', amountMilli: 1200, type: TransactionType.expense, categoryId: 'food', date: DateTime(2026, 6, 2), note: 'Lunch'));
    await repository.save(ExpenseTransaction(id: 'two', amountMilli: 5000, type: TransactionType.income, categoryId: 'food', date: DateTime(2026, 5, 2), note: 'Pay'));
    final result = await repository.getAll(query: 'Lunch', categoryId: 'food', type: TransactionType.expense, from: DateTime(2026, 6, 1), to: DateTime(2026, 7, 1));
    expect(result.map((item) => item.id), ['one']);
  });

  test('updates an existing row and deletes it', () async {
    final item = ExpenseTransaction(id: 'edit-me', amountMilli: 900, type: TransactionType.expense, categoryId: 'food', date: DateTime(2026, 6, 2));
    await repository.save(item);
    await repository.save(ExpenseTransaction(id: 'edit-me', amountMilli: 1800, type: TransactionType.income, categoryId: 'food', date: DateTime(2026, 6, 3), note: 'Refund'));
    expect((await repository.getAll()).single.amountMilli, 1800);
    await repository.delete('edit-me');
    expect(await repository.getAll(), isEmpty);
  });
}
