import 'dart:io';
import 'package:csv/csv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/data_providers.dart';
import '../../../app/providers.dart';
import '../../../core/async_panel.dart';
import '../../../core/currency.dart';
import '../../../core/category_label.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/transaction.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});
  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _search = TextEditingController();
  TransactionType? _type;
  String? _categoryId;
  DateTimeRange? _range;

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final asyncItems = ref.watch(transactionsProvider);
    final categories = ref.watch(categoriesProvider);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(appBar: AppBar(title: Text(l10n.transactions), actions: [IconButton(tooltip: l10n.exportCsv, onPressed: asyncItems.hasValue ? () => _export(asyncItems.requireValue) : null, icon: const Icon(Icons.ios_share))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: TextField(controller: _search, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.search, border: const OutlineInputBorder()), onChanged: (_) => setState(() {}))),
        SizedBox(height: 54, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(l10n.all), selected: _type == null, onSelected: (_) => setState(() => _type = null))),
          Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(l10n.expense), selected: _type == TransactionType.expense, onSelected: (_) => setState(() => _type = TransactionType.expense))),
          Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(l10n.incomeType), selected: _type == TransactionType.income, onSelected: (_) => setState(() => _type = TransactionType.income))),
          categories.when(data: (items) => Row(children: [
            for (final category in items) Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(categoryLabel(category.name, context)), selected: _categoryId == category.id, onSelected: (_) => setState(() => _categoryId = _categoryId == category.id ? null : category.id))),
          ]), loading: () => const SizedBox.shrink(), error: (e,s) => const SizedBox.shrink()),
          Padding(padding: const EdgeInsets.all(4), child: ActionChip(avatar: const Icon(Icons.date_range, size: 18), label: Text(_range == null ? l10n.date : '${DateFormat.Md(locale).format(_range!.start)}–${DateFormat.Md(locale).format(_range!.end)}'), onPressed: _pickDateRange)),
          if (_range != null) Padding(padding: const EdgeInsets.all(4), child: ActionChip(label: const Icon(Icons.close), onPressed: () => setState(() => _range = null))),
        ])),
        Expanded(child: asyncItems.when(
          loading: () => const AsyncPanel(loading: true, error: false, empty: false, child: SizedBox()),
          error: (e,s) => AsyncPanel(loading: false, error: true, empty: false, onRetry: () => ref.invalidate(transactionsProvider), child: const SizedBox()),
          data: (items) {
            final filtered = items.where((t) {
              final term = _search.text.trim().toLowerCase();
              final matchesSearch = term.isEmpty || t.note.toLowerCase().contains(term) || t.categoryId.toLowerCase().contains(term);
              final matchesType = _type == null || t.type == _type;
              final matchesCategory = _categoryId == null || t.categoryId == _categoryId;
              final matchesDate = _range == null || (!t.date.isBefore(DateTime(_range!.start.year, _range!.start.month, _range!.start.day)) && t.date.isBefore(DateTime(_range!.end.year, _range!.end.month, _range!.end.day + 1)));
              return matchesSearch && matchesType && matchesCategory && matchesDate;
            }).toList();
            final groups = <DateTime, List<ExpenseTransaction>>{};
            for (final item in filtered) { final day = DateTime(item.date.year,item.date.month,item.date.day); groups.putIfAbsent(day, () => []).add(item); }
            return AsyncPanel(loading: false, error: false, empty: filtered.isEmpty, child: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
              for (final entry in groups.entries) ...[
                Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: Text(DateFormat.yMMMMd(locale).format(entry.key), style: Theme.of(context).textTheme.titleSmall)),
                for (final t in entry.value) _TransactionTile(item: t, categoryName: categoryLabel(categories.value?.where((c) => c.id == t.categoryId).firstOrNull?.name ?? t.categoryId, context), locale: locale, onTap: () => context.push('/transaction/${t.id}'), onDelete: () => _delete(t)),
              ],
            ]));
          },
        )),
      ]));
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final value = await showDateRangePicker(context: context, firstDate: DateTime(now.year - 5), lastDate: DateTime(now.year + 1), initialDateRange: _range);
    if (value != null) setState(() => _range = value);
  }

  Future<bool> _delete(ExpenseTransaction item) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(l10n.confirmDelete), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)), TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete))]));
    if (yes == true) {
      await ref.read(transactionRepositoryProvider).delete(item.id);
      ref.invalidate(transactionsProvider); ref.invalidate(dashboardProvider); ref.invalidate(budgetsProvider);
      return true;
    }
    return false;
  }

  Future<void> _export(List<ExpenseTransaction> items) async {
    try {
      final rows = <List<dynamic>>[['id','amount_tnd','type','category_id','date','note'], ...items.map((t) => [t.id, (t.amountMilli / 1000).toStringAsFixed(3),t.type.name,t.categoryId,t.date.toIso8601String(),t.note])];
      final content = '\ufeff${Csv().encode(rows)}';
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}masrouf_transactions.csv');
      await file.writeAsString(content, flush: true);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'Masrouf - transactions'));
    } on Object catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)));
    }
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item, required this.categoryName, required this.locale, required this.onTap, required this.onDelete});
  final ExpenseTransaction item; final String categoryName, locale; final VoidCallback onTap; final Future<bool> Function() onDelete;
  @override
  Widget build(BuildContext context) => GestureDetector(onLongPress: () => onDelete(), child: Dismissible(key: ValueKey(item.id), direction: DismissDirection.endToStart, confirmDismiss: (_) => onDelete(), background: Container(color: Theme.of(context).colorScheme.errorContainer, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete_outline)), child: ListTile(onTap: onTap, leading: CircleAvatar(child: Icon(item.type == TransactionType.income ? Icons.south_west : Icons.north_east)), title: Text(item.note.isEmpty ? categoryName : item.note, maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(DateFormat.yMMMd(locale).format(item.date)), trailing: Text('${item.type == TransactionType.income ? '+' : '−'}${formatTnd(item.amountMilli, locale)}'))));
}
