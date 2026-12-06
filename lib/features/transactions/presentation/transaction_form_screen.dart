import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/data_providers.dart';
import '../../../app/providers.dart';
import '../../../core/currency.dart';
import '../../../core/category_label.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/transaction.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.transactionId});
  final String? transactionId;
  @override
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  TransactionType _type = TransactionType.expense;
  DateTime _date = DateTime.now();
  String? _categoryId;
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() { _amount.dispose(); _note.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final transactions = ref.watch(transactionsProvider);
    if (!_initialized && widget.transactionId != null && transactions.hasValue) {
      final old = transactions.requireValue.where((t) => t.id == widget.transactionId).firstOrNull;
      if (old != null) {
        _amount.text = (old.amountMilli / 1000).toStringAsFixed(3); _note.text = old.note;
        _type = old.type; _date = old.date; _categoryId = old.categoryId;
      }
      _initialized = true;
    }
    final isEditing = widget.transactionId != null;
    return Scaffold(appBar: AppBar(title: Text(isEditing ? l10n.editTransaction : l10n.addTransaction)), body: transactions.isLoading && isEditing
      ? const Center(child: CircularProgressIndicator())
      : transactions.hasError && isEditing ? _FormError(onRetry: () => ref.invalidate(transactionsProvider), message: l10n.errorGeneric)
      : categories.when(loading: () => const Center(child: CircularProgressIndicator()), error: (e,s) => _FormError(onRetry: () => ref.invalidate(categoriesProvider), message: l10n.errorGeneric), data: (items) {
        if (_categoryId == null && items.isNotEmpty) _categoryId = items.first.id;
        return Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
          SegmentedButton<TransactionType>(segments: [ButtonSegment(value: TransactionType.expense, label: Text(l10n.expense), icon: const Icon(Icons.north_east)), ButtonSegment(value: TransactionType.income, label: Text(l10n.incomeType), icon: const Icon(Icons.south_west))], selected: {_type}, onSelectionChanged: (v) => setState(() => _type = v.first)),
          const SizedBox(height: 20),
          TextFormField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.amount, prefixIcon: const Icon(Icons.payments_outlined), border: const OutlineInputBorder()), validator: (v) { try { parseTnd(v ?? ''); return null; } on FormatException { return l10n.amount; } }),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(initialValue: _categoryId, decoration: InputDecoration(labelText: l10n.category, border: const OutlineInputBorder()), items: items.map((c) => DropdownMenuItem(value: c.id, child: Text(categoryLabel(c.name, context)))).toList(), onChanged: (v) => setState(() => _categoryId = v), validator: (v) => v == null ? l10n.category : null),
          const SizedBox(height: 16),
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_month_outlined), title: Text(l10n.date), subtitle: Text(DateFormat.yMMMMd(Localizations.localeOf(context).toString()).format(_date)), onTap: _chooseDate),
          const SizedBox(height: 8), TextFormField(controller: _note, maxLength: 120, decoration: InputDecoration(labelText: l10n.note, border: const OutlineInputBorder())),
          const SizedBox(height: 20), FilledButton.icon(onPressed: _saving ? null : _save, icon: _saving ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check), label: Text(l10n.save)),
        ]));
      }));
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final chosen = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(now.year - 10), lastDate: DateTime(now.year + 2));
    if (chosen != null) setState(() => _date = chosen);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(transactionRepositoryProvider).save(ExpenseTransaction(id: widget.transactionId ?? ref.read(uuidProvider).v4(), amountMilli: parseTnd(_amount.text), type: _type, categoryId: _categoryId!, date: _date, note: _note.text.trim()));
      ref.invalidate(transactionsProvider); ref.invalidate(dashboardProvider); ref.invalidate(budgetsProvider);
      if (mounted) context.pop();
    } on Object catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)));
    } finally { if (mounted) setState(() => _saving = false); }
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.onRetry, required this.message});
  final VoidCallback onRetry; final String message;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(message), TextButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).retry))]));
}

