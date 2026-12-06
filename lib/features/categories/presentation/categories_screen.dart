import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../app/data_providers.dart';
import '../../../app/providers.dart';
import '../../../core/async_panel.dart';
import '../../../core/category_label.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/category.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final l10n = AppLocalizations.of(context);
    return Scaffold(appBar: AppBar(title: Text(l10n.category)), floatingActionButton: FloatingActionButton(onPressed: () => _editCategory(context, ref), child: const Icon(Icons.add)), body: categories.when(
      loading: () => const AsyncPanel(loading: true, error: false, empty: false, child: SizedBox()),
      error: (e,s) => AsyncPanel(loading: false, error: true, empty: false, onRetry: () => ref.invalidate(categoriesProvider), child: const SizedBox()),
      data: (items) => AsyncPanel(loading: false, error: false, empty: items.isEmpty, child: ListView(children: [for (final c in items) ListTile(leading: CircleAvatar(backgroundColor: Color(c.colorValue), child: Icon(_iconForCode(c.iconCode), color: Colors.white)), title: Text(categoryLabel(c.name, context)), onTap: () => _editCategory(context, ref, current: c), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _removeCategory(context, ref, c)))])),
    ));
  }
}

IconData _iconForCode(int code) {
  const icons = [Icons.restaurant, Icons.directions_bus, Icons.receipt_long, Icons.health_and_safety, Icons.movie, Icons.work, Icons.shopping_bag, Icons.home];
  return icons.where((icon) => icon.codePoint == code).firstOrNull ?? Icons.category_outlined;
}

Future<void> _editCategory(BuildContext context, WidgetRef ref, {ExpenseCategory? current}) async {
  final l10n = AppLocalizations.of(context);
  final name = TextEditingController(text: current?.name ?? '');
  final formKey = GlobalKey<FormState>();
  const colors = [0xffe9a23b,0xff457b9d,0xff8d6cab,0xffe76f51,0xff2a9d8f,0xff52b788,0xffe56b6f,0xff577590];
  const icons = [Icons.restaurant,Icons.directions_bus,Icons.receipt_long,Icons.health_and_safety,Icons.movie,Icons.work,Icons.shopping_bag,Icons.home];
  var color = current?.colorValue ?? colors.first;
  var icon = current?.iconCode ?? icons.first.codePoint;
  await showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context,setState) => AlertDialog(title: Text(l10n.category), content: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
    TextFormField(controller: name, maxLength: 32, decoration: InputDecoration(labelText: l10n.category), validator: (v) => v == null || v.trim().isEmpty ? l10n.category : null),
    Wrap(spacing: 8, children: [for (final c in colors) InkWell(onTap: () => setState(() => color=c), child: CircleAvatar(radius: 15, backgroundColor: Color(c), child: color == c ? const Icon(Icons.check, size: 17, color: Colors.white) : null))]),
    const SizedBox(height: 12), Wrap(spacing: 6, children: [for (final i in icons) IconButton(onPressed: () => setState(() => icon=i.codePoint), icon: Icon(i, color: icon == i.codePoint ? Theme.of(context).colorScheme.primary : null))]),
  ])), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l10n.cancel)), FilledButton(onPressed: () async {
    if (!formKey.currentState!.validate()) return;
    final id = current?.id ?? const Uuid().v4();
    await ref.read(categoryRepositoryProvider).save(ExpenseCategory(id: id, name: name.text.trim(), iconCode: icon, colorValue: color));
    ref.invalidate(categoriesProvider); if (dialogContext.mounted) Navigator.pop(dialogContext);
  }, child: Text(l10n.save))])));
  name.dispose();
}

Future<void> _removeCategory(BuildContext context, WidgetRef ref, ExpenseCategory category) async {
  final l10n = AppLocalizations.of(context);
  final confirm = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: Text(l10n.delete), content: Text('${category.name}\n\nThis also deletes its transactions and budgets.'), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.delete))]));
  if (confirm == true) {
    await ref.read(categoryRepositoryProvider).delete(category.id);
    ref.invalidate(categoriesProvider); ref.invalidate(transactionsProvider); ref.invalidate(dashboardProvider); ref.invalidate(budgetsProvider);
  }
}
