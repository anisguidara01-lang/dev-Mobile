import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/data_providers.dart';
import '../../../core/async_panel.dart';
import '../../../core/currency.dart';
import '../../../core/category_label.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/domain/transaction.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dashboardProvider);
    final categories = ref.watch(categoriesProvider);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(appBar: AppBar(title: Text(l10n.appName)), body: data.when(
      loading: () => const AsyncPanel(loading: true, error: false, empty: false, child: SizedBox()),
      error: (e, s) => AsyncPanel(loading: false, error: true, empty: false, onRetry: () => ref.invalidate(dashboardProvider), child: const SizedBox()),
      data: (value) => RefreshIndicator(onRefresh: () async => ref.invalidate(dashboardProvider), child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: [
        Card(color: Theme.of(context).colorScheme.primaryContainer, child: Stack(alignment: AlignmentDirectional.topEnd, children: [
          PositionedDirectional(top: 14, end: 14, child: Icon(Icons.account_balance_wallet_outlined, size: 86, color: Theme.of(context).colorScheme.primary.withAlpha(20))),
          Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.balance, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8), Text(formatTnd(value.balance, locale), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16), Row(children: [Expanded(child: _Metric(label: l10n.income, amount: value.income, locale: locale, color: Colors.green)), Expanded(child: _Metric(label: l10n.expenses, amount: value.expenses, locale: locale, color: Colors.red))]),
          ])),
        ])),
        const SizedBox(height: 20), Text(l10n.spendingByCategory, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: categories.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(l10n.errorGeneric),
              TextButton(onPressed: () => ref.invalidate(categoriesProvider), child: Text(l10n.retry)),
            ])),
            data: (cats) {
              if (value.categorySpending.isEmpty) return Center(child: Text(l10n.noData));
              final sections = value.categorySpending.entries.map((entry) {
                final category = cats.where((item) => item.id == entry.key).firstOrNull;
                return PieChartSectionData(
                  value: entry.value.toDouble(),
                  title: category == null ? '' : categoryLabel(category.name, context),
                  color: Color(category?.colorValue ?? 0xff126b59),
                  radius: 78,
                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                );
              }).toList();
              return PieChart(PieChartData(sections: sections, centerSpaceRadius: 30));
            },
          ),
        ),
        const SizedBox(height: 20), Text(l10n.lastSixMonths, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 12),
        SizedBox(height: 190, child: BarChart(BarChartData(maxY: (value.sixMonthSpending.fold<int>(0, (a,b) => a > b ? a : b) / 1000 * 1.2).clamp(1, double.infinity).toDouble(), titlesData: const FlTitlesData(show: false), borderData: FlBorderData(show: false), barGroups: List.generate(6, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: value.sixMonthSpending[i] / 1000, color: Theme.of(context).colorScheme.primary, width: 20, borderRadius: BorderRadius.circular(5))]))))),
        const SizedBox(height: 20), Text(l10n.recentTransactions, style: Theme.of(context).textTheme.titleLarge),
        for (final transaction in value.recent) ListTile(leading: Icon(transaction.type == TransactionType.income ? Icons.arrow_downward : Icons.arrow_upward, color: transaction.type == TransactionType.income ? Colors.green : Colors.red), title: Text(transaction.note.isEmpty ? categoryLabel(transaction.categoryId, context) : transaction.note), subtitle: Text(MaterialLocalizations.of(context).formatShortDate(transaction.date)), trailing: Text(formatTnd(transaction.amountMilli, locale)), onTap: () => context.push('/transaction/${transaction.id}')),
        if (value.recent.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l10n.emptyTransactions, textAlign: TextAlign.center)),
      ])),
    ));
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.amount, required this.locale, required this.color});
  final String label, locale; final int amount; final Color color;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label), Text(formatTnd(amount, locale), style: TextStyle(color: color, fontWeight: FontWeight.bold))]);
}

