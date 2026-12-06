# Masrouf

Masrouf is an offline-first Flutter expense tracker designed for Tunisian users. It stores money as integer millimes (1 TND = 1,000 millimes), so calculations remain exact to the dinar's three decimal places.

Public source repository: [anisguidara01-lang/dev-Mobile](https://github.com/anisguidara01-lang/dev-Mobile).

## Requirements

- Flutter stable with Dart 3.5 or newer
- Android Studio / Android SDK or Xcode for a device build

## Setup

Generate the native Android/iOS runner directories once if starting from this source-only checkout, then resolve packages and launch:

```sh
flutter create --platforms android,ios --project-name masrouf .
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

No server, account, or network connection is needed after dependencies have been downloaded. SQLite data lives in the app's private support directory. Appearance and language preferences are stored with `shared_preferences`.

## Features

- Dashboard with current-month income, spending, balance, category pie chart, and six-month spending chart
- Add, edit, search, filter, date-group, and swipe-delete transactions
- Per-category monthly budgets with 80% and 100% warnings
- Create, edit, and delete categories
- Share transactions as a UTF-8 CSV file
- Arabic RTL and French, following the device locale until the user chooses a language
- System, light, and dark appearance modes

## Structure

```text
lib/
├── app/                         # Riverpod providers, router, theme, app shell
├── core/                        # Currency formatting and reusable async state panel
├── features/
│   ├── budgets/{data,domain,presentation}/
│   ├── categories/{data,domain,presentation}/
│   ├── dashboard/presentation/
│   ├── settings/presentation/
│   └── transactions/{data,domain,presentation}/
├── l10n/                        # French and Arabic ARB catalogs
└── main.dart
test/                            # Repository and budget calculation tests
docs/                            # Project specification, AI review, screen report, talk outline
```

The SQLite schema is created and migrated by Drift in `lib/features/transactions/data/app_database.dart`. The application uses parameterized SQL through Drift's query executor; the schema is kept in the source and does not require generated code.

## Quality checks

Run `flutter analyze`, `flutter test`, and `flutter build apk --debug` from the project root. These three checks pass in the public GitHub Actions workflow. Tests use an in-memory Drift database and do not access personal data. Device-level checks should include Arabic layout direction, sharing a CSV, and restarting the app to confirm preferences and transactions persist.

## Project deliverables

The assignment's specification, critical AI-assistance report, screen documentation report, and oral presentation outline are in [`docs/`](docs/). The screenshot report lists the real emulator captures still required for the final academic submission.
