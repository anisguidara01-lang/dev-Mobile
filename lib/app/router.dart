import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/budgets/presentation/budgets_screen.dart';
import '../features/categories/presentation/categories_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/transactions/presentation/transaction_form_screen.dart';
import '../features/transactions/presentation/transactions_screen.dart';
import '../l10n/app_localizations.dart';

final routerProvider = Provider<GoRouter>((ref) => GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(builder: (context, state, child) => _AppShell(location: state.uri.path, child: child), routes: [
      GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/transactions', builder: (context, state) => const TransactionsScreen()),
      GoRoute(path: '/budgets', builder: (context, state) => const BudgetsScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
    ]),
    GoRoute(path: '/transaction/new', builder: (context, state) => const TransactionFormScreen()),
    GoRoute(path: '/transaction/:id', builder: (context, state) => TransactionFormScreen(transactionId: state.pathParameters['id']!)),
    GoRoute(path: '/categories', builder: (context, state) => const CategoriesScreen()),
  ],
));

class _AppShell extends StatelessWidget {
  const _AppShell({required this.location, required this.child});
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = [l10n.dashboard, l10n.transactions, l10n.budgets, l10n.settings];
    final paths = ['/', '/transactions', '/budgets', '/settings'];
    final icons = [Icons.space_dashboard_outlined, Icons.receipt_long_outlined, Icons.savings_outlined, Icons.settings_outlined];
    final index = paths.indexOf(location);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => context.go(paths[i]),
        destinations: List.generate(paths.length, (i) => NavigationDestination(icon: Icon(icons[i]), label: destinations[i]))),
      floatingActionButton: location == '/' || location == '/transactions'
          ? FloatingActionButton.extended(onPressed: () => context.push('/transaction/new'), icon: const Icon(Icons.add), label: Text(l10n.addTransaction))
          : null,
    );
  }
}
