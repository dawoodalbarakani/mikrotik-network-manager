# Flutter MVVM Architecture

## Product boundaries

- Single business owner; no reseller hierarchy.
- Self-hosted Flutter client with direct RouterOS communication. No backend or intermediary server.
- SQLite is local to each installation. No cloud sync or offline operation queue.
- Router and business operations require an online connection.
- Currency is YER.
- Portable backups are encrypted; router credentials remain in platform secure storage and must be re-entered on another device.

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
      presentation/
        view_models/
        views/
    navigation/
      presentation/
        views/
  l10n/
```

Add `domain/` when business rules justify it and `data/` when persistence or external I/O is introduced. Do not create empty layers preemptively.

## MVVM rules

- Views are declarative: render state, handle layout, and dispatch user intent.
- Views do not access SQLite, secure storage, or RouterOS.
- ViewModels own presentation state and orchestration; they do not contain widget code.
- Inject dependencies through constructors at the composition root.
- Keep state immutable and expose read-only state to views.
- Dispose ChangeNotifier/ViewModel instances at the owning lifecycle boundary.
- Do not add a service locator or global mutable application state.

## Navigation and motion

- Route names are constants in `AppRoutes`.
- Route resolution is centralized in `AppRouter`.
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
- Never fabricate router connectivity, subscriber counts, traffic, revenue, or other operational metrics.

## Router onboarding scope

- The first router workflow captures a display name, IP/hostname, RouterOS API port, and username.
- The view model validates required fields, port range, and duplicate address/port pairs.
- A profile is explicitly marked unverified; saving its details does not test the RouterOS API.
- This initial iteration keeps profiles in memory for the current app session only. SQLite persistence, platform secure credential storage, and a real RouterOS API handshake are separate required implementation steps.
- Passwords are not collected or stored until platform secure storage is integrated.

## Quality gates

Run `flutter gen-l10n`, `dart format lib test`, `flutter analyze`, and `flutter test`. CI runs these checks on pushes and pull requests.
