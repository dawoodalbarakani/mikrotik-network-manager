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
- Backup: consistent SQLite snapshot, encrypted portable package, validation, import/export, and safe restore.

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

## Backup and restore architecture
### Portable backup package
- Use a documented, versioned file format (proposed extension: `.mtnmbackup`).
- Package a consistent SQLite snapshot with a small manifest. The manifest records format version, app version, schema version, creation timestamp (UTC), database identifier, and checksum/size metadata.
- Encrypt the complete exported package with authenticated encryption. Use a user-provided recovery passphrase and a password-based KDF so the file can be decrypted on a different device. The final cipher and KDF parameters must be selected from maintained Flutter-compatible implementations during the Phase 0 spike.
- Never include RouterOS passwords, API tokens, or other secrets stored in platform secure storage. These credentials are re-entered on the destination device.

### Export flow
1. Require an authenticated owner/admin session and show what data is included.
2. Create a transactionally consistent SQLite snapshot using the online backup API or a safe quiesced snapshot; account for WAL.
3. Run integrity checks and calculate a checksum over the snapshot.
4. Build the versioned package and encrypt it; ask the user to confirm and retain the recovery passphrase separately.
5. Save via the platform file picker/share sheet to a user-selected destination.
6. Report success only after the exported file is confirmed written and package verification succeeds.

### Import and restore flow
1. User selects a backup file using the platform file picker.
2. Validate the package header/format and request its recovery passphrase.
3. Authenticate/decrypt the package; reject wrong passphrases, tampering, truncation, and unsupported format versions.
4. Check app/schema compatibility. Permit restore into the same schema or a supported forward migration; reject newer/incompatible schemas without modifying active data.
5. Restore the database to a temporary local file, run SQLite integrity and domain-level validation, and verify manifest metadata/checksum.
6. Display source backup time and destination database state; warn that restore replaces the current database and does not merge records.
7. Require explicit owner/admin confirmation. Preserve the existing DB, close active handles, and replace atomically where platform filesystem semantics permit.
8. Reopen the DB, verify it, then mark restore successful. If replacement or verification fails, recover the preserved prior DB.
9. Prompt the owner to re-enter/reconnect router credentials because device secure storage is intentionally not portable.

### Cross-device semantics
- Each device has an independent local database.
- Export/import is an explicit, user-initiated point-in-time snapshot transfer.
- Restoring on device B replaces B's current database with the selected snapshot; it does not merge B's changes with device A.
- If both devices have newer changes, the user must select the authoritative backup. No silent conflict resolution, background sync, cloud storage, or shared live database is provided.
- File transfer is through user-controlled mechanisms (USB, local file transfer, trusted messaging/storage chosen by the user); the app does not operate a transfer server.

## Security and permissions
- Local staff roles gate app screens and business actions.
- OS device authentication/lock can protect local access.
- Direct router security depends on RouterOS user policy and network access controls.
- Use a dedicated least-privilege RouterOS account; avoid storing credentials in logs or exported reports.
- A user with full device/filesystem access may bypass local app-level permissions; do not represent them as server-enforced security.
- Audit router writes, voucher issue/void, refunds, role changes, and backup/restore locally.
- Treat backup packages as sensitive. Use authenticated encryption, never log passphrases or key material, and do not claim that file encryption protects a compromised/unlocked destination device.

## Quality gates
- Unit tests for state transitions, money calculations, validation, and permissions.
- Adapter contract tests for RouterOS v6/v7.
- Integration tests against real or virtual RouterOS devices.
- SQLite migration, consistent snapshot, encryption/authentication, corruption rejection, cross-device import, restore rollback, and schema-compatibility tests.
- Platform tests for secure credential storage, file picker/share flows, atomic replacement behavior, and direct network connectivity.

## Explicit non-goals
No backend, cloud service, multi-tenant SaaS, reseller hierarchy, offline queue, sync engine, PostgreSQL, microservices, or arbitrary RouterOS scripting.
