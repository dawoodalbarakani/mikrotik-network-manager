# MikroTik Network Manager

A self-hosted Flutter client for a single MikroTik network.

## Product constraints
- The Flutter app connects directly to MikroTik routers; there is no backend or intermediary server.
- Application data is local SQLite per installation.
- Router operations are online-only; no offline queue or sync.
- Portable backups are encrypted and transferred manually.
- Currency: YER.

## Development
Install Flutter stable, then run `flutter pub get`, `flutter gen-l10n`, and `flutter run`.

Quality checks: `dart format lib test`, `flutter analyze`, and `flutter test`.

## Navigation
Named routes live in `lib/app/navigation/app_routes.dart` and are resolved by `AppRouter`. Dashboard, Routers, Subscribers, Packages, and Settings destinations are wired. Non-dashboard destinations currently show explicit placeholders until their business behavior is implemented.

## Architecture
Feature-first MVVM; views render localized state and dispatch user intent, while ViewModels own presentation state. Add data/domain layers only when real persistence or I/O is introduced. See [Flutter MVVM architecture](docs/architecture/FLUTTER_MVVM.md).
