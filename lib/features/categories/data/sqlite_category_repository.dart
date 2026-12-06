import '../domain/category.dart';
import '../domain/category_repository.dart';
import '../../transactions/data/app_database.dart';

class SqliteCategoryRepository implements CategoryRepository {
  const SqliteCategoryRepository(this.db);
  final MasroufDatabase db;

  @override
  Future<List<ExpenseCategory>> getAll() async {
    final rows = await db.customSelect('SELECT * FROM categories ORDER BY name').get();
    if (rows.isEmpty) await _seedDefaults();
    final all = await db.customSelect('SELECT * FROM categories ORDER BY name').get();
    return all.map((r) => ExpenseCategory(id: r.read('id'), name: r.read('name'), iconCode: r.read('icon_code'), colorValue: r.read('color_value'))).toList(growable: false);
  }

  Future<void> _seedDefaults() async {
    const defaults = <(String, String, int, int)>[
      ('food', 'Food', 0xe532, 0xfff4a261), ('transport', 'Transport', 0xe530, 0xff457b9d),
      ('bills', 'Bills', 0xef6e, 0xff8d6cab), ('health', 'Health', 0xe1d5, 0xffe76f51),
      ('leisure', 'Leisure', 0xe40f, 0xff2a9d8f), ('salary', 'Salary', 0xe8f9, 0xff52b788),
    ];
    await db.transaction(() async {
      for (final c in defaults) {
        await db.customStatement('INSERT OR IGNORE INTO categories(id,name,icon_code,color_value) VALUES(?,?,?,?)', [c.$1, c.$2, c.$3, c.$4]);
      }
    });
  }

  @override
  Future<void> save(ExpenseCategory c) => db.customStatement('''INSERT INTO categories(id,name,icon_code,color_value) VALUES(?,?,?,?)
    ON CONFLICT(id) DO UPDATE SET name=excluded.name, icon_code=excluded.icon_code, color_value=excluded.color_value''', [c.id,c.name,c.iconCode,c.colorValue]);

  @override
  Future<void> delete(String id) async {
    await db.transaction(() async {
      await db.customStatement('DELETE FROM budgets WHERE category_id=?', [id]);
      await db.customStatement('DELETE FROM transactions WHERE category_id=?', [id]);
      await db.customStatement('DELETE FROM categories WHERE id=?', [id]);
    });
  }
}
