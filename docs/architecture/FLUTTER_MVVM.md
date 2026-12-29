# Flutter MVVM Foundation — Design

## Intent
Establish the first real Flutter application slice for MikroTik Network Manager. The foundation should be easy to navigate, test, and extend while keeping approved constraints: one business, self-hosted, YER, local SQLite, online-only workflows, direct device-to-router connectivity, and manual encrypted backup transfer.

## Goals
- Create a runnable Flutter application foundation with Arabic (RTL) and English (LTR).
- Use feature-first MVVM: Views render and dispatch intent; ViewModels own presentation state and orchestration; repositories/data sources are introduced only when a real feature needs persistence or I/O.
- Establish a small Material 3 design system with light/dark themes, semantic colors, spacing, typography, accessible controls, and responsive layouts.
- Keep navigation and app composition explicit and small.
- Add tests and CI checks before growing feature scope.

## Non-goals for this slice
- No RouterOS connection implementation yet.
- No SQLite schema, migrations, backup encryption, or file transfer implementation yet.
- No authentication, staff-role enforcement, sales, Hotspot, or User Manager workflows yet.
- No backend, cloud service, sync engine, service locator, dependency-injection framework, or speculative abstraction.
- No claim that the UI router status is live; until the RouterOS feature exists it is an explicit not-configured state.

## Approaches considered
1. **Feature-first MVVM (selected):** organize by product feature, keep View/ViewModel together, and add domain/data boundaries only when a feature has meaningful rules or I/O. Use Flutter ChangeNotifier for the initial ViewModel and constructor injection at the composition root. This is the smallest clear approach for the current app.
2. **Full Clean Architecture from day one:** create domain, application, data, and presentation layers for every feature. Useful when multiple implementations or complex business rules exist, but here it creates empty interfaces and boilerplate before those needs are real.
3. **Single-layer screens with setState:** quickest for a throwaway demo, but business orchestration would drift into widgets as RouterOS, SQLite, and accounting arrive. It does not meet the requested MVVM boundary.

## Architecture
- lib/app/: application composition, theme, and localization setup.
- lib/core/: only genuinely shared primitives; do not pre-create empty services.
- lib/features/<feature>/presentation/views/: Flutter widgets and screen layout.
- lib/features/<feature>/presentation/view_models/: state and user-intent orchestration.
- Feature domain/ and data/ folders are added only when concrete rules or external I/O justify them.
- Views depend on ViewModels, never on SQLite or RouterOS clients.
- ViewModels depend on narrow repositories/use cases when introduced; infrastructure stays behind those contracts.
- Compose dependencies in main.dart or the app composition root; no global service locator.

## UX and visual direction
- Material 3, calm network-operations dashboard, clear hierarchy, generous touch targets, restrained color, and clear textual status (never color alone).
- Arabic is the initial product language with real RTL layout; English is also supported.
- Light, dark, and system theme support.
- Compact layouts use bottom navigation; wider layouts use a navigation rail when the app grows beyond the initial screen.
- Every feature defines loading, empty, error, success, disabled, and destructive states before shipping.
- The initial dashboard shows that no router has been configured yet. It must not present invented live metrics or fake connected status.

## Quality and security
- Sound null safety, const widgets where practical, directional layout APIs, semantic labels, scalable text, and keyboard/focus support.
- No secrets in source control or SQLite. Router credentials use platform secure storage in the RouterOS feature.
- Tests cover ViewModel behavior, screen rendering, RTL/LTR, empty states, and important user interactions.
- CI runs formatting, static analysis, and Flutter tests.
- Platform builds and physical-device checks are reported separately from automated tests.

## Initial acceptance
- A clean Flutter checkout resolves dependencies and launches the app.
- Arabic and English localization resolve through Flutter generated localization API.
- Light/dark themes render with Material 3.
- The initial dashboard has a truthful not-configured state and a clear primary next action.
- ViewModels are independently testable and views contain no business/data access.
- dart format, flutter analyze, and flutter test pass in CI.