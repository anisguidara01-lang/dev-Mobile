# Rapport critique d'intégration de l'IA

## Méthode et transparence

Le projet a été produit dans une seule session d'assistance à partir d'un brief utilisateur global. Les trois entrées ci-dessous sont des extraits verbatim de ce brief, soumis ensemble et non trois appels séparés. Les sorties citées sont des extraits du code source produit durant cette session. Les versions de bibliothèques ont été vérifiées sur pub.dev; le code généré a ensuite été revu par rapport aux exigences et au schéma métier.

## Cas 1 — Architecture Flutter

**Prompt soumis (extrait exact)** : « Architecture: feature-first folder structure with clean separation (data / domain / presentation). State management: Riverpod. Local database: Drift (SQLite), Tables: transactions, categories, budgets. Navigation: go_router. »

**Sortie IA (extrait de `lib/app/router.dart`)** :

```dart
ShellRoute(builder: (context, state, child) => _AppShell(location: state.uri.path, child: child), routes: [
  GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
  GoRoute(path: '/transactions', builder: (context, state) => const TransactionsScreen()),
  GoRoute(path: '/budgets', builder: (context, state) => const BudgetsScreen()),
])
```

**Évaluation et validation humaine** : le routage shell conserve la navigation principale; l'identifiant de modification est un paramètre de chemin. La base a été explicitement relue pour vérifier les trois tables, les contraintes de montant, les clés étrangères, les index et l'unicité du budget mensuel. Le code utilise des requêtes SQL paramétrées via Drift. `flutter analyze` et la compilation APK debug ont passé sur Flutter stable dans GitHub Actions. La revue d'intégrité SQLite sur appareil reste à faire.

## Cas 2 — Précision monétaire et budget

**Prompt soumis (extrait exact)** : « currency: TND, 3 decimals » et « Monthly budget per category with a progress bar; show a warning when spending reaches 80% and 100%. »

**Sortie IA (extrait de `lib/features/budgets/domain/budget.dart`)** :

```dart
double get ratio => limitMilli <= 0 ? 0 : spentMilli / limitMilli;
bool get warning80 => ratio >= 0.8 && ratio < 1;
bool get exceeded => ratio >= 1;
```

**Évaluation et validation humaine** : les valeurs monétaires sont des entiers en millimes, et non des doubles, dans le domaine et la base; le double n'est utilisé que pour la barre visuelle. Les seuils sont inclusifs à 80 % et à 100 %. Les tests couvrent la limite exacte, un dépassement, un budget nul et les entrées négatives; la suite de tests CI est passée. Cette solution suppose une dépense cumulée non négative et rejette les paramètres négatifs dans le calculateur.

## Cas 3 — Parcours utilisateur et accès plateforme

**Prompt soumis (extrait exact)** : « Transactions list with search, filters (date range, category, type), and grouping by day. » et « Export transactions to CSV and share it. »

**Sortie IA (extrait de `lib/features/transactions/presentation/transactions_screen.dart`)** :

```dart
final content = '\ufeff${Csv().encode(rows)}';
final file = File('${dir.path}${Platform.pathSeparator}masrouf_transactions.csv');
await file.writeAsString(content, flush: true);
await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'Masrouf - transactions'));
```

**Évaluation et validation humaine** : le contenu inclut le BOM UTF-8 pour améliorer l'ouverture dans les tableurs, et passe par la feuille de partage du système. Le filtre de dates traite la borne finale comme inclusive au niveau du jour. Le partage depuis un tableur francophone et le partage natif Android/iOS restent à vérifier sur appareil; le runner CI n'a pas simulé ces services de plateforme.

## Corrections et limites

- Les six catégories fournies sont enregistrées avec des identifiants stables; les libellés arabes standards sont affichés dans l'interface.
- Le modèle monétaire a été conçu dès le départ en entiers millimes dans le domaine et la base; aucune précision binaire flottante n'est utilisée pour les opérations comptables.
- Les résultats asynchrones sont conservés au niveau des fournisseurs; les écrans présentent chargement, erreur avec reprise et état vide.
- L'assistance IA ne remplace pas la revue de sécurité des données, l'essai sur appareils réels ni l'évaluation académique. GitHub Actions a exécuté avec succès `flutter analyze`, tous les tests et `flutter build apk --debug`.

## Répartition du binôme

À compléter par l'équipe : membre A — architecture, base et domaine; membre B — interfaces, validation et documentation; revue croisée — analyse, tests sur appareil et rapport final. Les identités et la répartition réelle doivent être remplacées par les informations du binôme.
