# MikroTik Network Manager

A self-hosted Flutter client for managing a single MikroTik network.

## Product constraints

- The Flutter app connects directly to MikroTik routers; there is no backend or intermediary server.
- Application data is intended for local SQLite per installation.
- Router operations are online-only; no offline queue or cloud sync.
- Portable backups are encrypted and transferred manually.
- Currency: YER.

## Current app foundation

- Feature-first MVVM, Material 3 light/dark themes, Arabic RTL and English LTR.
- Adaptive navigation: bottom navigation on compact layouts and navigation rail on wide layouts.
- Central named routes with reduced-motion-aware fade/slide transitions.
- Router onboarding captures a display name, address, API port, and username; it validates required fields and duplicate endpoints.
- Router profiles are currently session-only and marked **Not tested**. No RouterOS connection or persistent storage is claimed yet.
- Password collection is intentionally deferred until platform secure storage is integrated.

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

See [Flutter MVVM architecture](docs/architecture/FLUTTER_MVVM.md) for design constraints and next implementation boundaries.
