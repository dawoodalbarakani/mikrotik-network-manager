# Architecture — Direct Router Connection / Single Business

## System shape

    Flutter app (Android / iOS / Windows / macOS / Linux)
           |                         |
           | direct RouterOS API     | local persistence
           v                         v
      MikroTik routers          SQLite on device
      (v6 / v7)                 + secure OS credential store

There is no application backend, cloud service, or proxy between the app and routers.

## App modules
- UI: responsive screens and Arabic RTL / English localization.
- Local identity: owner and staff accounts/roles for application workflows.
- Router registry: addresses, ports, TLS settings, version metadata; secrets stored separately in OS secure storage.
- RouterOS integration: direct v6 classic API and v7 REST/classic API adapters.
- Capability detection: determine supported operations from RouterOS version, package, configuration, and live checks.
- Hotspot: servers, profiles, users, sessions, and local user provisioning.
- User Manager: separately gated operations, only when verified for the target package/version.
- Voucher: generation, provisioning, status, printing/export.
- Sales: YER checkout, receipts, payments, cash shifts, refunds, expenses.
- Reports: local queries over SQLite.
- Backup: SQLite backup, validation, restore, and export.

## Direct connection behavior
- The app connects to the configured router address directly from the device.
- v6 commonly uses the classic RouterOS API; v7 may use REST over HTTPS or the classic API. Select based on tested support and configuration.
- Do not expose arbitrary command execution to ordinary UI actions; use a small allowlisted set of typed operations.
- A timeout after a write is an unknown result, not proof of failure. Read router state before retrying to avoid duplicate users/vouchers.
- Router management access should be restricted to LAN/VPN or a tightly controlled allowlist; do not recommend exposing management ports openly to the internet.

## Local data model
Keep the schema simple for one business:
- app_users and roles
- routers (non-secret connection metadata)
- packages and voucher_batches
- vouchers and provisioning_attempts
- sales, sale_lines, payments, refunds
- cashboxes, shifts, cash_movements
- expenses
- audit_events
- schema_migrations

No organizations, tenants, reseller_accounts, distributor hierarchy, or commission ledger in the initial scope.

## SQLite
- One local database file per app installation.
- Use migrations and foreign-key constraints.
- Enable WAL where supported and keep transactions short.
- Store YER monetary values as integer minor units.
- Store timestamps in UTC.
- Do not place a live DB on a network share.
- No server-side DB, remote DB, or automatic multi-device sync.

## Credential storage
Store router passwords/API secrets in OS secure storage, not ordinary SQLite columns. SQLite stores only a reference/key identifier and non-secret connection metadata. Provide clear re-authentication behavior if a secret is missing or secure storage is reset.

## Backup and restore
1. Use the SQLite online backup API or a safe closed/quiesced snapshot.
2. Validate the backup using integrity_check and checksum.
3. Include app/schema version and timestamp in metadata.
4. Restore to a temporary file first; validate before replacing the active DB.
5. Preserve the previous DB until restored data passes validation.
6. Explain that backup transfer between devices is snapshot migration, not synchronization.
7. Never claim backup/restore success until checks complete.

## Security and permissions
- Local staff roles gate app screens and business actions.
- OS device authentication/lock can protect local access.
- Direct router security depends on RouterOS user policy and network access controls.
- Use a dedicated least-privilege RouterOS account; avoid storing credentials in logs or exported reports.
- A user with full device/filesystem access may bypass local app-level permissions; do not represent them as server-enforced security.
- Audit router writes, voucher issue/void, refunds, role changes, and backup/restore locally.

## Quality gates
- Unit tests for state transitions, money calculations, validation, and permissions.
- Adapter contract tests for RouterOS v6/v7.
- Integration tests against real or virtual RouterOS devices.
- SQLite migration, backup, corruption rejection, and restore tests.
- Platform tests for secure credential storage and direct network connectivity.

## Explicit non-goals
No backend, cloud service, multi-tenant SaaS, reseller hierarchy, offline queue, sync engine, PostgreSQL, microservices, or arbitrary RouterOS scripting.
