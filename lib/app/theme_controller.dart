import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers.dart';

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
final localeProvider = NotifierProvider<LocaleController, String?>(LocaleController.new);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final stored = ref.watch(preferencesProvider).getString('themeMode');
    return ThemeMode.values.firstWhere((mode) => mode.name == stored, orElse: () => ThemeMode.system);
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesProvider).setString('themeMode', mode.name);
  }
}

class LocaleController extends Notifier<String?> {
  @override
  String? build() => ref.watch(preferencesProvider).getString('locale');

  Future<void> setLocale(String? locale) async {
    state = locale;
    if (locale == null) {
      await ref.read(preferencesProvider).remove('locale');
    } else {
      await ref.read(preferencesProvider).setString('locale', locale);
    }
  }
}
