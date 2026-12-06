# Cahier des charges — Masrouf

## Présentation générale

Masrouf est une application mobile Flutter de suivi des dépenses personnelles destinée aux utilisateurs tunisiens. Elle fonctionne hors ligne et conserve les données dans une base SQLite locale. Sa valeur ajoutée est la saisie rapide des mouvements en TND, avec précision au millime, le suivi visuel des plafonds mensuels et l'interface en français ou en arabe RTL.

## Problématique et solution

Les utilisateurs qui suivent leurs dépenses avec des notes ou des feuilles de calcul perdent le contexte des achats et découvrent tardivement les dépassements. Masrouf centralise les revenus, dépenses, catégories et plafonds; le tableau de bord donne une synthèse du mois tandis que les alertes de budget rendent les dépassements visibles. Aucune connexion réseau ou inscription n'est nécessaire.

## Utilisateurs cibles

- Étudiant ou jeune actif qui veut suivre des petites dépenses quotidiennes.
- Ménage qui souhaite répartir ses dépenses par catégories et fixer des limites mensuelles.
- Utilisateur arabophone ou francophone ayant besoin d'une interface lisible dans sa langue.

Les contextes visés sont la saisie immédiate après un achat, la revue hebdomadaire, le contrôle de budget et l'export ponctuel de données.

## Exigences fonctionnelles

1. Créer, modifier et supprimer une transaction avec montant strictement positif, type, catégorie, date et note facultative.
2. Créer, renommer et supprimer des catégories avec couleur et icône; amorcer les catégories Food, Transport, Bills, Health, Leisure et Salary.
3. Créer et modifier un budget mensuel par catégorie. Calculer les dépenses de la période; avertir dès 80 % puis à 100 %.
4. Afficher revenus, dépenses et solde du mois, dépenses par catégorie et barres des six derniers mois.
5. Rechercher les transactions par note ou catégorie; filtrer par type, catégorie et intervalle de dates; regrouper par jour.
6. Produire un CSV UTF-8 partagé avec l'API native de la plateforme.
7. Proposer français et arabe (RTL), respecter la langue du téléphone par défaut et mémoriser un choix manuel.
8. Proposer le thème système, clair et sombre, avec mémorisation du choix.

## Architecture et données

Flutter Material 3 et Dart null-safety; séparation par fonctionnalité et couches `data`, `domain`, `presentation`. Riverpod fournit l'état et l'injection, go_router gère les routes, Drift exécute SQLite, fl_chart dessine les graphiques, intl formate dates et montants.

| Table | Champs principaux | Règles |
|---|---|---|
| `categories` | id, name, icon_code, color_value | id text primaire |
| `transactions` | id, amount_milli, type, category_id, date_millis, note | montant entier positif; type income/expense |
| `budgets` | id, category_id, month_key, limit_milli | limite entière positive; unicité catégorie/mois |

Les montants sont stockés en millimes entiers pour éviter les erreurs d'arrondi binaires. L'interface affiche trois décimales en TND. Les préférences d'interface sont séparées de la base métier et stockées par `shared_preferences`.

## Structure et navigation

```text
MasroufApp
└── ShellRoute (barre de navigation)
    ├── /               Tableau de bord
    ├── /transactions   Liste / recherche / filtres / export
    ├── /budgets        Progression et édition des budgets
    └── /settings       Thème / langue / catégories
        └── /categories Gestion des catégories
/transaction/new       Création
/transaction/:id       Édition avec identifiant en paramètre
```

Le formulaire transmet l'identifiant par route, lit la transaction depuis le dépôt, enregistre les modifications, puis invalide les vues dépendantes. La suppression met à jour la liste, le tableau de bord et les budgets. Les opérations SQLite restent locales.

## Exigences non fonctionnelles

- Aucun compte utilisateur, serveur ou permission réseau.
- Interface adaptative Material 3 et direction RTL issue de la locale arabe.
- États de chargement, erreur, données vides et réessai sur les pages reposant sur des données.
- Tests unitaires sur le dépôt SQLite et les seuils de calcul des budgets.
- Export à la demande; aucun partage automatique de données.

## Validation prévue

Exécuter `flutter analyze` puis `flutter test`. Vérifier sur émulateur : création/modification/suppression, montants à trois décimales, dépassements 80/100 %, filtres et regroupement journalier, export CSV, fonctionnement hors ligne, RTL, thème et persistance après redémarrage.
