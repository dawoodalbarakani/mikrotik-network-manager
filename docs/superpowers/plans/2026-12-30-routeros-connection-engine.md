# RouterOS Connection Engine Implementation Plan

> **For agentic workers:** Use this plan task-by-task; each task ends with a runnable verification step.

**Goal:** Ship the production RouterOS v6 API client first (plaintext login from v6.43 and legacy MD5 challenge-response before v6.43), then add RouterOS v7 support as a distinct follow-up phase. Keep EasyLoading configured globally.

**Architecture:** The presentation layer invokes a domain connection tester backed by a native Dart v6 API client. The client also exposes a sequential authenticated API session. The connection test opens one socket and closes it after reading identity/resource; SQLite stores an explicit TLS setting only.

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

### Task 1: RouterOS v6 protocol framing, login and executable API session

**Files:** Create `lib/features/routers/data/router_os_api_client.dart`; create `test/features/routers/data/router_os_api_client_test.dart`.

- [x] Add tests for v6.43+ plaintext login, pre-v6.43 MD5 challenge response, authentication traps, command query words and multi-row replies.
- [x] Add a loopback TCP protocol peer to exercise the real production socket client; the peer is test-only and never used by the app.
- [x] Implement the production v6 API session with bounded framing, login compatibility, sequential command execution, TLS certificate validation and timeouts.
- [ ] Run focused v6 protocol tests and the full Flutter suite.

### Task 2: TLS profile persistence and orchestration

**Files:** Modify router profile, SQLite schema/repository, add-router form, ViewModel, router list; create domain tester and data adapter; update both ARB files and SQLite/ViewModel tests.

- [x] Test TLS flag persistence and ViewModel connection states.
- [x] Add schema v2 migration with default `use_tls = 0`.
- [x] Add TLS switch and one-shot test action; show Verified only after real identity/resource reads.
- [ ] Run all Flutter tests and analyzer.

### Task 3: EasyLoading and CI regression

**Files:** Modify `pubspec.yaml`, `lib/app/app.dart`, and the existing dashboard widget test.

- [x] Install `flutter_easyloading ^4.0.2` and configure one root host with auto brightness, RTL-safe defaults, and short result durations.
- [x] Fix the obsolete TestFlutterView size/ratio setters exposed by the last CI run.
- [ ] Run formatter, localization generation, analyzer and test suite.

### Task 4: RouterOS v7 compatibility (separate phase)

- [ ] Add v7-specific reply handling and capability coverage without changing the validated v6 login behavior.
- [ ] Verify the v7 client against a real RouterOS v7 device before marking v7 support complete.
