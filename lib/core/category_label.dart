import 'package:flutter/widgets.dart';
import '../l10n/app_localizations.dart';

String categoryLabel(String name, BuildContext context) {
  final arabic = AppLocalizations.of(context).localeName == 'ar';
  return switch (name.toLowerCase()) {
    'food' => arabic ? 'الطعام' : 'Alimentation',
    'transport' => arabic ? 'النقل' : 'Transport',
    'bills' => arabic ? 'الفواتير' : 'Factures',
    'health' => arabic ? 'الصحة' : 'Santé',
    'leisure' => arabic ? 'الترفيه' : 'Loisirs',
    'salary' => arabic ? 'الراتب' : 'Salaire',
    _ => name,
  };
}
