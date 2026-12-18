# Finfold Admin Console (Flutter)

A separate Flutter admin-side application based on the supplied Finfold Admin HTML reference.

## Project structure

```text
lib/
  main.dart
  screens/
    admin_screens.dart
```

All admin UI and screen logic are kept inside the `screens` folder. There are no separate `widgets/` or `models/` folders. Reusable UI pieces (such as cards, labels, and panels) are kept in the screen implementation file.

## Included admin screens
- Admin sign-in
- Overview dashboard
- User management
- Categories
- Subscription catalog
- Reports and support
- Announcements

## Run
1. Open this folder in VS Code.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Demo limitations
This is a front-end prototype with sample data and in-memory changes. Changes reset when the app restarts. Sign-in accepts any email/password and is not connected to real authentication. No backend/API, database persistence, email delivery, or push notifications are configured.

The personal user app remains separate; this ZIP contains the admin side only.
