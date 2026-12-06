import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';

class AsyncPanel extends StatelessWidget {
  const AsyncPanel({super.key, required this.loading, required this.error, required this.empty, required this.child, this.onRetry});
  final bool loading, error, empty;
  final Widget child;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(l10n.errorGeneric), TextButton(onPressed: onRetry, child: Text(l10n.retry))]));
    if (empty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noData, textAlign: TextAlign.center)));
    return child;
  }
}
