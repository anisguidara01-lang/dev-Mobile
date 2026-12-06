import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme_controller.dart';
import '../../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return Scaffold(appBar: AppBar(title: Text(l10n.settings)), body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(l10n.appearance, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8),
      SegmentedButton<ThemeMode>(segments: [ButtonSegment(value: ThemeMode.system, label: Text(l10n.system), icon: const Icon(Icons.brightness_auto)), ButtonSegment(value: ThemeMode.light, label: Text(l10n.light), icon: const Icon(Icons.light_mode_outlined)), ButtonSegment(value: ThemeMode.dark, label: Text(l10n.dark), icon: const Icon(Icons.dark_mode_outlined))], selected: {mode}, onSelectionChanged: (v) => ref.read(themeModeProvider.notifier).setMode(v.first)),
      const SizedBox(height: 24), Text(l10n.language, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8),
      DropdownButtonFormField<String>(initialValue: locale ?? 'system', decoration: InputDecoration(labelText: l10n.language, border: const OutlineInputBorder()), items: [DropdownMenuItem(value: 'system', child: Text(l10n.system)), const DropdownMenuItem(value: 'fr', child: Text('Français')), const DropdownMenuItem(value: 'ar', child: Text('العربية'))], onChanged: (value) => ref.read(localeProvider.notifier).setLocale(value == 'system' ? null : value)),
      const SizedBox(height: 16), ListTile(leading: const Icon(Icons.category_outlined), title: Text(l10n.category), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/categories')),
      const Divider(), ListTile(leading: const Icon(Icons.currency_exchange), title: const Text('TND'), subtitle: const Text('Dinar tunisien · 3 décimales')),
      const SizedBox(height: 12), Text('Masrouf · Hors ligne d’abord', style: Theme.of(context).textTheme.bodySmall),
    ]));
  }
}
