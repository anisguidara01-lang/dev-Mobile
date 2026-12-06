import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Drift-backed SQLite database. SQL is explicit here so the schema remains
/// readable and generation-free while still using Drift's migrations/executor.
class MasroufDatabase extends GeneratedDatabase {
  MasroufDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'masrouf.sqlite'));

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  Iterable<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await customStatement('''CREATE TABLE categories (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            icon_code INTEGER NOT NULL,
            color_value INTEGER NOT NULL
          )''');
          await customStatement('''CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            amount_milli INTEGER NOT NULL CHECK(amount_milli > 0),
            type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
            category_id TEXT NOT NULL REFERENCES categories(id),
            date_millis INTEGER NOT NULL,
            note TEXT NOT NULL DEFAULT ''
          )''');
          await customStatement('''CREATE TABLE budgets (
            id TEXT PRIMARY KEY,
            category_id TEXT NOT NULL REFERENCES categories(id),
            month_key TEXT NOT NULL,
            limit_milli INTEGER NOT NULL CHECK(limit_milli > 0),
            UNIQUE(category_id, month_key)
          )''');
          await customStatement('CREATE INDEX transactions_date_idx ON transactions(date_millis)');
          await customStatement('CREATE INDEX transactions_category_idx ON transactions(category_id)');
        },
      );
}
