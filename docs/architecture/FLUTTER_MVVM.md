# Flutter MVVM Architecture

## Product boundaries

- Single business owner; no reseller hierarchy.
- Self-hosted Flutter client with direct RouterOS communication. No backend or intermediary server.
- SQLite is local to each installation. No cloud sync or offline operation queue.
- Router and business operations require an online connection.
- Currency is YER.
- Router metadata is stored in SQLite; passwords are stored in OS-backed secure storage and excluded from portable backups.

## Feature-first structure

```text
lib/
  app/
    navigation/
    theme/
    widgets/
  features/
    dashboard/
      presentation/
        view_models/
        views/
    routers/
      data/
      domain/
        entities/
        repositories/
      presentation/
        view_models/
        views/
    navigation/
      presentation/
        views/
  l10n/
```

Add layers when a real boundary requires them; do not create empty layers preemptively.

## MVVM rules

- Views are declarative: render state, handle layout, and dispatch user intent.
- Views do not access SQLite, secure storage, or RouterOS.
- ViewModels own presentation state and orchestration; they do not contain widget code.
- Repositories define feature data access; concrete SQLite implementations stay in the data layer.
- Credential storage has a separate domain contract and a platform adapter backed by flutter_secure_storage.
- Inject dependencies through constructors at the composition root.
- Keep state immutable and expose read-only state to views.
- Dispose ChangeNotifier/ViewModel instances at the owning lifecycle boundary.
- Do not add a service locator or global mutable application state.

## Local database

- AppDatabase owns schema creation and versioning.
- Database file lives in the application support directory.
- Schema version 1 contains router metadata only; passwords and other secrets are not stored in SQLite.
- A unique SQLite index prevents duplicate case-insensitive address/API-port pairs.
- API port range is also constrained by the database.
- SqliteRouterRepository maps database rows to immutable domain entities.
- Database access is injected into the repository; the ViewModel knows only the repository contract.
- SQLite is currently initialized through sqflite_common_ffi for native Flutter targets.

## Credential storage

- PlatformRouterCredentialStore wraps flutter_secure_storage.
- Password keys are scoped to the persisted router ID.
- The router password is never part of RouterProfile, SQLite rows, diagnostic messages, or portable backups.
- Router creation writes metadata first, then the password; if secure storage fails, the ViewModel compensates by deleting the password key and removing the newly created metadata row.
- Cross-store compensation is best-effort rather than a distributed transaction. A rollback failure is surfaced as a generic persistence failure without exposing secret values.
- Secure-storage values are device-local. Moving a portable database backup to another device requires entering router credentials again.

## Navigation and motion

- Route names are constants in AppRoutes.
- Route resolution is centralized in AppRouter.
- Route transitions use a short fade plus subtle vertical movement with ease-out/ease-in curves.
- Transitions respect the platform reduced-motion preference and become immediate when animations are disabled.
- Top-level destinations use replacement navigation to avoid duplicate tab history.
- Compact layouts use Material 3 NavigationBar; wide layouts use NavigationRail.
- Unknown paths show a localized not-found page.

## UX and visual direction

- Content hierarchy first: typography, spacing, alignment, and restrained color.
- Material 3 color schemes generated from one seed for light and dark modes.
- Motion communicates navigation and state changes; it is not decorative.
- Touch targets, focus behavior, contrast, text scaling, and RTL/LTR layouts are first-class.
- Empty states provide a clear primary action and concise explanation.
- Loading, storage-error, retry, and save-feedback states are part of the router workflow.
- Never fabricate router connectivity, subscriber counts, traffic, revenue, or other operational metrics.

## Router onboarding scope

- The router form captures display name, IP/hostname, RouterOS API port, username, and password.
- The ViewModel validates required metadata and port range; SQLite enforces endpoint uniqueness.
- Router metadata is persisted and reloaded on application startup.
- Passwords are persisted only in platform secure storage, separately from router metadata.
- A profile is explicitly marked unverified; saving its details does not test the RouterOS API.
- A real RouterOS API handshake and connection lifecycle are not implemented yet.

## Quality gates

Run flutter gen-l10n, dart format lib test, flutter analyze, and flutter test. CI runs these checks on pushes and pull requests.
