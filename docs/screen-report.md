# Rapport de présentation visuelle — Masrouf

Les captures d'écran finales doivent être prises sur émulateur ou téléphone après exécution de l'application. Le SDK Flutter et un émulateur ne sont pas disponibles dans l'environnement de préparation; aucun faux écran n'est présenté comme une capture réelle. La CI a compilé l'APK debug. Ajouter les images dans `docs/screenshots/` puis remplacer les emplacements ci-dessous avant remise.

## Tableau de bord

**Capture à ajouter :** `docs/screenshots/dashboard-fr.png` et `dashboard-ar.png`.

Le tableau de bord met en avant le solde, les revenus et dépenses du mois, la répartition des dépenses par catégorie et l'évolution des six derniers mois. Un bouton d'action flottant mène à la saisie.

## Liste des transactions

**Capture à ajouter :** `docs/screenshots/transactions.png`.

La liste propose recherche, filtres de type, catégorie et intervalle de dates. Les mouvements sont groupés par jour; un balayage permet la suppression après confirmation.

## Saisie / modification

**Capture à ajouter :** `docs/screenshots/transaction-form.png`.

Le formulaire saisit le type, le montant TND, la catégorie, la date et une note facultative. Le montant est validé et stocké en millimes.

## Budgets

**Capture à ajouter :** `docs/screenshots/budgets.png`.

Chaque budget affiche le montant consommé, la limite et une barre de progression. Les seuils de 80 % et de 100 % déclenchent une indication visuelle.

## Réglages et catégories

**Capture à ajouter :** `docs/screenshots/settings-ar.png` et `categories.png`.

Les réglages permettent de sélectionner le thème et la langue. L'interface arabe adopte le sens RTL. L'écran des catégories permet l'ajout, la modification de nom, icône et couleur, et la suppression.

## Liste de vérification des captures

- Montrer des montants réalistes en trois décimales, avec données de démonstration non personnelles.
- Inclure le tableau de bord et un exemple de budget au-dessus de 80 %.
- Capturer au moins un écran en français et un en arabe RTL.
- Masquer toute notification, identité ou donnée personnelle avant la remise.
