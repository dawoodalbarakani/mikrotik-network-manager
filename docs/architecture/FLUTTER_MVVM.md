# Flutter MVVM Foundation — Design

## Intent
Establish a runnable Flutter application for MikroTik Network Manager while preserving the approved product constraints: single business, self-hosted, YER, local SQLite, online-only workflows, direct device-to-router connectivity, and manual encrypted backup transfer.

## Goals
- Arabic RTL and English LTR localization.
- Feature-first MVVM with testable ViewModels and thin declarative Views.
- Material 3 light/dark themes and responsive layouts.
- Centralized named navigation.
- Tests and CI before feature expansion.

## Non-goals for this foundation
- No RouterOS connection implementation yet.
- No SQLite schema, migrations, backup encryption, or file transfer implementation yet.
- No authentication, staff-role enforcement, sales, Hotspot, or User Manager workflows yet.
- No backend, cloud service, sync engine, service locator, or speculative abstraction.
- No fabricated router status or operational metrics.

## Architecture
- `lib/app/`: composition, navigation, and theme.
- `lib/features/<feature>/presentation/views/`: screen layout and user interaction.
- `lib/features/<feature>/presentation/view_models/`: immutable presentation state and orchestration.
- Add domain/data layers only when concrete business rules or persistence/external I/O exist.
- Views never access SQLite, secure storage, or RouterOS directly.
- Dependencies are constructor-injected from the app composition root.
- ViewModels are owned and disposed by the appropriate lifecycle owner.

## Navigation
- `AppRoutes` is the single source of truth for top-level route names.
- `AppRouter` resolves named routes centrally.
- Current destinations: Dashboard, Routers, Subscribers, Packages, Settings.
- Dashboard's primary action opens Routers; the app bar opens Settings; the Material 3 NavigationBar switches the primary feature destinations.
- Top-level tab changes use replacement navigation to avoid duplicate tab history.
- Unrecognized paths show a localized not-found page.
- Router, subscriber, package, and settings destinations are explicitly marked as placeholders until their workflows are implemented.

## UX and visual direction
- Material 3, restrained network-operations palette, readable hierarchy, and generous touch targets.
- Arabic and English are first-class; Flutter localization delegates provide RTL/LTR directionality.
- Light, dark, and system theme modes.
- Directional padding and scrollable content support compact screens and mirrored layouts.
- Empty/not-configured states must be explicit; never invent live metrics or claim connectivity.

## Quality and security
- Sound null safety, const widgets where practical, semantics, scalable text, and focus/keyboard support.
- Router credentials must use platform secure storage when RouterOS integration is added; never store secrets in source control or SQLite.
- Tests cover initial ViewModel state, locale resolution, directionality, dashboard empty state, and primary navigation.
- CI runs localization generation, formatting, static analysis, and Flutter tests.
- Platform builds and physical-device checks remain separate verification gates.

## Acceptance
- Flutter stable resolves dependencies and launches the app.
- Arabic and English localization resolve through generated Flutter localization APIs.
- Light/dark Material 3 themes are configured.
- Dashboard truthfully reports that no router is configured.
- Named routes are centralized and all top-level destinations resolve.
- Formatting, analysis, and tests pass in CI.
