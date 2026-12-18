# Finfold — Personal Finance Flutter App

A Flutter personal-finance app based on the supplied Finfold prototype.

## Run

Open a terminal in the folder containing `pubspec.yaml`, then run:

```bash
flutter pub get
flutter run
```

## App structure

- `lib/main.dart` — app entry point; creates fresh in-memory app state
- `lib/app.dart` — theme and app-level routing
- `lib/models/` — transaction and subscription models
- `lib/state/app_controller.dart` — shared in-memory state and app actions
- `lib/screens/` — splash, local demo sign-in, home, activity, add/edit transaction, budgets, subscriptions, settings/profile, and navigation
- `lib/widgets/` — reusable dashboard widgets
- `lib/theme/` — light and dark themes

## Included personal-finance features

- Splash and local demo sign-in/sign-up
- Personal dashboard with balance, monthly income/expenses, snapshot, and recent activity
- Add, edit, and delete personal transactions
- Activity history and transaction details
- Add, adjust, and remove monthly budgets
- Add, pause/resume, and delete subscriptions
- Profile editing, theme, currency display, and hide-amounts setting
- Clear current-session personal data

## Data behavior

- `shared_preferences` has been removed from `pubspec.yaml` and the Dart source.
- The app uses `AppController` as shared in-memory state across screens.
- Transactions, budgets, subscriptions, profile, and preferences are not written to disk.
- The app starts with empty transactions, budgets, and subscriptions every time it launches.
- The sign-in screen is a local demo flow only; it does not authenticate with a server.
- Company-finance features and business transaction mode are not included in this personal-finance version.
- Currency changes the displayed currency label only; it does not convert stored amounts.

## Notes

The Android/iOS platform folders are included. After extracting the project, run `flutter pub get` from the project root before running or building it.
