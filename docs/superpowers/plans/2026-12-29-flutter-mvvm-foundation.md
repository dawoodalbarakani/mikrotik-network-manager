# Flutter MVVM Foundation Implementation Plan

> For agentic workers: use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox syntax for tracking.

**Goal:** Create the first runnable Flutter app foundation using feature-first MVVM, Arabic/English localization, an accessible Material 3 design system, and a truthful network-management dashboard.

**Architecture:** Keep app composition and themes under lib/app; organize product UI by feature. Views render state and dispatch user intent. ViewModels own presentation state and can be tested without widgets. Add repositories and data/domain layers only when a feature introduces real persistence or I/O.

**Tech Stack:** Flutter stable, Dart null safety, Material 3, Flutter localization generation, ChangeNotifier for the initial ViewModel, flutter_lints, Flutter test SDK.

**Spec:** docs/architecture/FLUTTER_MVVM.md

## Global Constraints
- Single-business product; no reseller hierarchy.
- Self-hosted Flutter client; no backend or intermediary server.
- Direct device-to-router communication when RouterOS integration is implemented.
- Local SQLite only; manual encrypted backup transfer; no live database sharing or sync engine.
- Online-only router and business operations.
- Currency is YER; do not invent financial metrics in the initial dashboard.
- Arabic RTL and English LTR are first-class.
- Keep dependencies minimal; no service locator or speculative Clean Architecture scaffolding.

## Review Focus
- Arabic RTL layout with embedded RouterOS identifiers and numeric values: verify directionality and no clipping.
- Large text scaling and compact widths: verify dashboard controls remain reachable.
- Not-configured router state: ensure no UI implies a live router connection or fabricated statistics.
- Theme contrast in light and dark modes: verify readable text and status indicators.
- ViewModel lifecycle: ensure listeners are disposed and async work cannot update a disposed view model.

---

### Task 1: Flutter project and localization foundation

**Files:** Create pubspec.yaml, analysis_options.yaml, l10n.yaml, lib/main.dart, lib/app/app.dart, lib/app/theme/app_theme.dart, lib/l10n/app_en.arb, lib/l10n/app_ar.arb, and test/app/app_localization_test.dart.

**Interfaces:** Produces MikroTikManagerApp, generated AppLocalizations, and AppTheme.light/dark.

- [ ] Add a widget test asserting supported locales include ar and en, and the localized app title resolves for both.
- [ ] Run flutter test test/app/app_localization_test.dart; expected initial failure until localization/app setup exists.
- [ ] Add minimal Flutter package metadata, localization generation config, ARB strings, app entrypoint, MaterialApp configuration, and light/dark Material 3 themes.
- [ ] Run flutter gen-l10n and flutter test test/app/app_localization_test.dart; expected PASS.
- [ ] Run dart format lib test and flutter analyze; expected no issues.

### Task 2: Dashboard ViewModel and state contract

**Files:** Create lib/features/dashboard/presentation/view_models/dashboard_view_model.dart and test/features/dashboard/presentation/view_models/dashboard_view_model_test.dart.

**Interfaces:** Produces immutable DashboardState and DashboardViewModel extends ChangeNotifier. Initial state exposes router status notConfigured; it must not contain fabricated metrics or claim connectivity.

- [ ] Write tests for initial not-configured state and that the ViewModel can be disposed without leaking listeners.
- [ ] Run the focused test and confirm missing types fail for the expected reason.
- [ ] Implement the minimal immutable state and ViewModel; do not add repository abstractions until router/data features exist.
- [ ] Run the focused test; expected PASS.

### Task 3: Responsive dashboard UI

**Files:** Create lib/features/dashboard/presentation/views/dashboard_page.dart and lib/features/dashboard/presentation/widgets/status_summary_card.dart; modify lib/app/app.dart; create test/features/dashboard/presentation/views/dashboard_page_test.dart.

**Interfaces:** Dashboard consumes DashboardViewModel through constructor injection. UI copy comes only from generated AppLocalizations.

- [ ] Add widget tests for Arabic RTL, English LTR, the not-configured state, and the primary router setup action.
- [ ] Run focused widget tests and confirm they fail before the screen implementation.
- [ ] Implement the Material 3 dashboard with responsive constraints, directional spacing, semantic status text, and a clear empty/not-configured state.
- [ ] Run focused widget tests; expected PASS.
- [ ] Run formatting, analyzer, and full Flutter tests; expected PASS.

### Task 4: CI and developer documentation

**Files:** Create .github/workflows/flutter-ci.yml; modify README.md; create docs/architecture/FLUTTER_MVVM.md.

**Interfaces:** CI validates formatting, analysis, and tests on pull requests and pushes. Architecture document describes allowed dependency direction and the feature-first MVVM convention.

- [ ] Add CI steps for Flutter setup, dependency resolution, formatting check, analyzer, and tests.
- [ ] Document setup commands, localization generation, app run/test commands, and architecture rules.
- [ ] Review the Git diff for accidental secrets, unnecessary dependencies, empty abstractions, and claims of unimplemented functionality.

## Completion checks
Run from repository root: flutter pub get; flutter gen-l10n; dart format --output=none --set-exit-if-changed lib test; flutter analyze; flutter test.

The implementation is complete only when these commands have actual passing output. Platform builds and device tests remain separate gates.