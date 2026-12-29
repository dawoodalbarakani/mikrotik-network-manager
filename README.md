# MikroTik Network Manager

A self-hosted Flutter client for managing a single MikroTik network.

## Product constraints

- The Flutter app connects directly to MikroTik routers; there is no backend or intermediary server.
- Application data is stored in a local SQLite database per installation.
- Router operations are online-only; there is no offline queue or cloud sync.
- Portable backups are designed to be encrypted and transferred manually.
- Router credentials are intentionally not collected yet. When added, secrets will be stored only in platform secure storage and excluded from portable backups.
- Currency: YER.

## Current application foundation

- Feature-first MVVM with constructor-injected repository boundaries.
- Material 3 light/dark themes, Arabic RTL and English LTR.
- Adaptive navigation: NavigationBar on compact layouts and NavigationRail on wide layouts.
- Central named routes and reduced-motion-aware transitions.
- Router profiles are persisted locally in SQLite and reloaded on app startup.
- Router endpoints are unique by case-insensitive address and API port.
- Router profiles remain explicitly **Not tested** until a real RouterOS API handshake is implemented.
- No RouterOS connection, credential persistence, subscriber management, or backup/restore flow is claimed as complete yet.

## Build status

The repository currently contains Flutter/Dart source and tests, but does not yet contain generated native platform runner directories (Android, iOS, Windows, macOS, or Linux). Installable app builds are therefore still pending platform scaffolding and device validation.

## Development

Install Flutter stable, then run:

```bash
flutter pub get
flutter gen-l10n
flutter run
```

Quality checks:

```bash
dart format lib test
flutter analyze
flutter test
```

See [Flutter MVVM architecture](docs/architecture/FLUTTER_MVVM.md) and [SQLite operations](docs/SQLITE_OPERATIONS.md) for implementation constraints.
