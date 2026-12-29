# RouterOS Connection Engine Implementation Plan

> **For agentic workers:** Use this plan task-by-task; each task ends with a runnable verification step.

**Goal:** Add a secure RouterOS API connection test and initialize EasyLoading globally.

**Architecture:** The presentation layer invokes a domain connection tester, backed by a native Dart API client. Router transport uses one socket per test and closes it after reading identity/resource; SQLite stores an explicit TLS setting only.

**Tech Stack:** Flutter/Dart, `dart:io`, `crypto`, `flutter_easyloading`, SQLite.

**Spec:** `docs/superpowers/specs/2026-12-30-routeros-connection-design.md`

## Global Constraints
- Keep RouterOS passwords in OS secure storage only.
- Validate TLS certificates using platform trust; do not add an insecure bypass.
- Bound socket connect/read operations and protocol word size.
- Preserve the feature branch; do not merge or open a PR.

## Review Focus
- Malformed or oversized protocol lengths must fail without unbounded allocation.
- Router closes socket mid-reply; surface a connection error and release resources.
- Invalid TLS certificate must fail closed.
- Legacy challenge bytes must be parsed as hexadecimal and never logged.
- Existing v1 SQLite profiles must migrate to `use_tls = 0`.

---

### Task 1: Protocol framing and connection client

**Files:** Create `lib/features/routers/data/router_os_api_client.dart`; create `test/features/routers/data/router_os_api_client_test.dart`.

- [ ] Test variable-length word framing boundaries.
- [ ] Verify a local TCP mock accepts login and returns identity/resource replies.
- [ ] Implement bounded frame decoding, login compatibility, command trap handling, TLS defaults, and timeouts.
- [ ] Run focused protocol tests.

### Task 2: TLS profile persistence and orchestration

**Files:** Modify router profile, SQLite schema/repository, add-router form, ViewModel, router list; create domain tester and data adapter; update both ARB files and SQLite/ViewModel tests.

- [ ] Test TLS flag persistence and ViewModel connection states.
- [ ] Add schema v2 migration with default `use_tls = 0`.
- [ ] Add TLS switch and one-shot test action; show Verified only after real identity/resource reads.
- [ ] Run all Flutter tests and analyzer.

### Task 3: EasyLoading and CI regression

**Files:** Modify `pubspec.yaml`, `lib/app/app.dart`, and the existing dashboard widget test.

- [ ] Install `flutter_easyloading ^4.0.2` and configure one root host with auto brightness, RTL-safe defaults, and short result durations.
- [ ] Fix the obsolete TestFlutterView size/ratio setters exposed by the last CI run.
- [ ] Run formatter, localization generation, analyzer and test suite.
