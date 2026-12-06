import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../app/data_providers.dart';
import '../../../app/providers.dart';
import '../../../core/async_panel.dart';
import '../../../core/currency.dart';
import '../../../core/category_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../budgets/domain/budget.dart';
import '../../budgets/domain/budget_calculator.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetsProvider);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(appBar: AppBar(title: Text(l10n.budgets)), floatingActionButton: FloatingActionButton.extended(onPressed: () => _showBudgetForm(context, ref), icon: const Icon(Icons.add), label: Text(l10n.addBudget)),
      body: budgets.when(loading: () => const AsyncPanel(loading: true, error: false, empty: false, child: SizedBox()), error: (e,s) => AsyncPanel(loading: false, error: true, empty: false, onRetry: () => ref.invalidate(budgetsProvider), child: const SizedBox()), data: (rows) => AsyncPanel(loading: false, error: false, empty: rows.isEmpty, child: RefreshIndicator(onRefresh: () async => ref.invalidate(budgetsProvider), child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        for (final row in rows) _BudgetCard(name: categoryLabel(row.categoryName, context), progress: const BudgetCalculator().calculate(spentMilli: row.spentMilli, limitMilli: row.budget.limitMilli), locale: locale, warning80: l10n.warning80, warning100: l10n.warning100, onEdit: () => _showBudgetForm(context, ref, categoryId: row.budget.categoryId, initialLimit: row.budget.limitMilli)),
      ])))));
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.name, required this.progress, required this.locale, required this.warning80, required this.warning100, required this.onEdit});
  final String name, locale, warning80, warning100; final BudgetProgress progress; final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) {
    final color = progress.exceeded ? Theme.of(context).colorScheme.error : progress.warning80 ? Colors.orange : Theme.of(context).colorScheme.primary;
    return Card(margin: const EdgeInsets.only(bottom: 12), child: InkWell(onTap: onEdit, borderRadius: BorderRadius.circular(16), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Expanded(child: Text(name, style: Theme.of(context).textTheme.titleMedium)), Text('${formatTnd(progress.spentMilli, locale)} / ${formatTnd(progress.limitMilli, locale)}')]),
      const SizedBox(height: 12), LinearProgressIndicator(value: progress.ratio.clamp(0, 1), minHeight: 8, borderRadius: BorderRadius.circular(8), color: color),
      if (progress.warning80 || progress.exceeded) Padding(padding: const EdgeInsets.only(top: 8), child: Text(progress.exceeded ? warning100 : warning80, style: TextStyle(color: color, fontWeight: FontWeight.w600))),
    ]))));
  }
}

Future<void> _showBudgetForm(BuildContext context, WidgetRef ref, {String? categoryId, int? initialLimit}) async {
  final l10n = AppLocalizations.of(context);
  final categories = await ref.read(categoriesProvider.future);
  if (!context.mounted || categories.isEmpty) return;
  final formKey = GlobalKey<FormState>();
  final amount = TextEditingController(text: initialLimit == null ? '' : (initialLimit / 1000).toStringAsFixed(3));
  var selected = categoryId ?? categories.first.id;
  await showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setState) => AlertDialog(title: Text(l10n.addBudget), content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
    DropdownButtonFormField<String>(initialValue: selected, decoration: InputDecoration(labelText: l10n.category), items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(categoryLabel(c.name, context)))).toList(), onChanged: categoryId == null ? (v) => setState(() => selected = v ?? selected) : null),
    TextFormField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.budgetLimit), validator: (v) { try { parseTnd(v ?? ''); return null; } on FormatException { return l10n.budgetLimit; } }),
  ])), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)), FilledButton(onPressed: () async {
    if (!formKey.currentState!.validate()) return;
    await ref.read(budgetRepositoryProvider).save(CategoryBudget(id: const Uuid().v4(), categoryId: selected, month: DateTime.now(), limitMilli: parseTnd(amount.text)));
    ref.invalidate(budgetsProvider); if (dialogContext.mounted) Navigator.pop(dialogContext);
  }, child: Text(l10n.save))])));
  amount.dispose();
}
