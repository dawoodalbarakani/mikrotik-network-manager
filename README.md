# MikroTik Network Manager

A self-hosted Flutter client for managing a single MikroTik network.

## Product constraints

- The Flutter app connects directly to MikroTik routers; there is no backend or intermediary server.
- Application data is stored in a local SQLite database per installation.
- Router operations are online-only; there is no offline queue or cloud sync.
- Portable backups are designed to be encrypted and transferred manually; backup/restore is not implemented yet.
- Router metadata is stored in SQLite. Router passwords are stored separately using platform secure storage and are excluded from portable backups.
- Currency: YER.

## Current application foundation

- Feature-first MVVM with constructor-injected repository boundaries.
- Material 3 light/dark themes, Arabic RTL and English LTR.
- Adaptive navigation: NavigationBar on compact layouts and NavigationRail on wide layouts.
- Central named routes and reduced-motion-aware transitions.
- Router profiles are persisted locally in SQLite and reloaded on app startup.
- Router passwords are written to OS-backed secure storage; they are never written to SQLite.
- Router creation rolls back the new metadata record if credential storage fails.
- Router endpoints are unique by case-insensitive address and API port.
- Native RouterOS v6 and v7 binary API clients support plaintext login on v6.43+ and the legacy MD5 challenge-response fallback for older v6 releases.
- The clients open real TCP or certificate-validated API-SSL sockets and expose sequential API command execution.
- RouterOS 7.18+ `!empty` replies are recognized explicitly; the parser continues through `!done` to preserve session framing. The app selects v6/v7 support from the returned RouterOS version without a second probe.
- The connection check reads `/system/identity/print` and `/system/resource/print`; a profile is marked **Verified** only after both real replies are received.
- The dashboard reads live identity, RouterOS version, CPU load, memory, uptime, board and CPU details directly from the selected router. It never fills missing device metrics with sample values; refresh is user-triggered and the last successful reading remains visible if a later refresh fails.
- Network interfaces are read directly from `/interface/print`, with one-shot RX/TX counters from `/interface/monitor-traffic`. The feature is read-only, refresh is user-triggered, and unsupported per-interface counters remain unavailable rather than being fabricated.
- PPPoE subscriber accounts and live sessions are read directly from `/ppp/secret/print` and `/ppp/active/print`. Create, edit, enable/disable and delete operations use RouterOS API commands and the secret's internal `.id`; password values are sent only in-memory during create or explicit password changes and are never persisted or read back.
- Flutter 3.50 deprecates the in-SDK Material import; it is temporarily retained with a targeted analyzer ignore because the pinned EasyLoading 4.0.2 dependency still targets that library. Revisit the Material package migration when EasyLoading supports `material_ui`.
- Automated protocol, dashboard, and interface repository tests use a loopback TCP peer; testing against a physical RouterOS device is still required before declaring device-level validation complete.

## Live RouterOS CI checks

The normal Flutter suite uses a loopback RouterOS API peer. Optional device-level smoke tests connect over strict TLS to the isolated CHR test routers hosted on the MikroTik development node:

- v6 host: `v6.momken.com` (default mapped API port: `18728`)
- v7 host: `v7.momken.com` (default mapped API port: `18729`)

Both public endpoints terminate TLS with a dedicated lab CA; the live-test workflow installs the committed public CA certificate before connecting. TLS is enabled by default. The host firewall allows the mapped ports only from the published GitHub Actions IPv4 ranges and refreshes that allowlist every 12 hours. The CHR API services are restricted to the QEMU host gateway and expose only a dedicated read-only `ci-smoke` account. To opt in, set the GitHub Actions repository variable `ROUTEROS_LIVE_TESTS=true`. Configure these repository Actions secrets: `ROUTEROS_V6_USERNAME=ci-smoke`, `ROUTEROS_V6_PASSWORD`, `ROUTEROS_V7_USERNAME=ci-smoke`, and `ROUTEROS_V7_PASSWORD`. The two test routers currently share the same generated read-only password. Optional variables `ROUTEROS_V6_PORT` and `ROUTEROS_V7_PORT` override the default TLS ports; `ROUTEROS_V6_TLS` and `ROUTEROS_V7_TLS` default to `true`.

Do not enable the live step until both CHR instances are running, API ports are reachable from GitHub-hosted runners, and dedicated least-privilege test accounts plus firewall restrictions are configured. Never commit router credentials or disable TLS certificate validation.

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
