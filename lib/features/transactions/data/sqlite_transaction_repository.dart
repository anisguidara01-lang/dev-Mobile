import 'package:drift/drift.dart';
import '../domain/transaction.dart';
import '../domain/transaction_repository.dart';
import 'app_database.dart';

class SqliteTransactionRepository implements TransactionRepository {
  const SqliteTransactionRepository(this.db);
  final MasroufDatabase db;

  @override
  Future<List<ExpenseTransaction>> getAll({String? query, DateTime? from, DateTime? to, String? categoryId, TransactionType? type}) async {
    final clauses = <String>[];
    final args = <Variable<Object>>[];
    if (query != null && query.trim().isNotEmpty) {
      clauses.add('(t.note LIKE ? OR c.name LIKE ?)');
      final value = '%${query.trim()}%';
      args..add(Variable<String>(value))..add(Variable<String>(value));
    }
    if (from != null) {
      clauses.add('t.date_millis >= ?');
      args.add(Variable<int>(from.millisecondsSinceEpoch));
    }
    if (to != null) {
      clauses.add('t.date_millis < ?');
      args.add(Variable<int>(to.millisecondsSinceEpoch));
    }
    if (categoryId != null) {
      clauses.add('t.category_id = ?');
      args.add(Variable<String>(categoryId));
    }
    if (type != null) {
      clauses.add('t.type = ?');
      args.add(Variable<String>(type.name));
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final rows = await db.customSelect('''SELECT t.* FROM transactions t
      JOIN categories c ON c.id=t.category_id $where ORDER BY t.date_millis DESC''', variables: args).get();
    return rows.map((row) => ExpenseTransaction(
      id: row.read<String>('id'),
      amountMilli: row.read<int>('amount_milli'),
      type: TransactionType.values.byName(row.read<String>('type')),
      categoryId: row.read<String>('category_id'),
      date: DateTime.fromMillisecondsSinceEpoch(row.read<int>('date_millis')),
      note: row.read<String>('note'),
    )).toList(growable: false);
  }

  @override
  Future<void> save(ExpenseTransaction transaction) async {
    await db.customStatement('''INSERT INTO transactions(id, amount_milli, type, category_id, date_millis, note)
      VALUES(?, ?, ?, ?, ?, ?) ON CONFLICT(id) DO UPDATE SET amount_milli=excluded.amount_milli,
      type=excluded.type, category_id=excluded.category_id, date_millis=excluded.date_millis, note=excluded.note''',
      [transaction.id, transaction.amountMilli, transaction.type.name, transaction.categoryId,
        transaction.date.millisecondsSinceEpoch, transaction.note]);
  }

  @override
  Future<void> delete(String id) => db.customStatement('DELETE FROM transactions WHERE id=?', [id]);
}
