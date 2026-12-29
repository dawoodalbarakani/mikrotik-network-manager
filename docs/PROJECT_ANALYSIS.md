# Project Analysis — MikroTik Network Manager

## Product vision
A cross-platform application for one network owner/operator to manage MikroTik routers, Hotspot and supported User Manager functions, issue vouchers, record sales, and maintain lightweight accounts. The application connects directly to each router from the running app. There is no application server, cloud backend, or intermediary API.

## Approved decisions
| Area | Decision | Consequence |
|---|---|---|
| Business model | Single | One owner/business and its staff; no reseller tree or tenant hierarchy |
| Deployment | Self-hosted | Install/run the application under the owner's control; no mandatory cloud service |
| Currency | YER | Store integer minor units and currency code YER; centralize display and rounding |
| Connectivity | Online-only | Router operations and business actions requiring router access need live connectivity; no offline queue/sync |
| Database | SQLite only | SQLite is the only application database, stored locally with the application |
| Backup/restore | Required | Local backup, validation, restore, and manual export/import between devices |
| Device continuity | Manual transfer | User moves a backup file between devices when needed; no live sharing or automatic synchronization |

## Users
- Owner/admin: manages settings, staff accounts, routers, packages, sales, and reports.
- Operator: manages router connections, Hotspot, and supported User Manager operations.
- Cashier: sells vouchers, records payments, prints receipts, and closes cash shifts.
- Accountant: reviews sales, refunds, expenses, cash movements, and summaries.

## Architecture decision
- Clients: Flutter for Android, iOS, Windows, macOS, and Linux.
- Router connectivity: direct client-to-router connections using RouterOS classic API and/or REST where supported. No backend proxy.
- Persistence: local SQLite only. No PostgreSQL, remote DB, or server-side application service.
- RouterOS integration: separate v6 classic API and v7 REST/classic API adapters. Detect exact capabilities at runtime.
- User Manager: expose only operations proven for the exact RouterOS version, package, and configuration.
- Self-hosted means the app and its local data are controlled by the owner; no cloud dependency.
- Each installation owns its own SQLite database. A user may manually export a backup from one device and import it on another. This transfers a point-in-time snapshot; it does not merge data or establish ongoing synchronization.
- Never open one active SQLite database concurrently from multiple devices or use a network-shared live database file.

## Single-business scope
No reseller/distributor hierarchy, commissions, tenant isolation, or SaaS billing. Use simple staff roles and permissions within one business.

## SQLite constraints
SQLite is local to each app installation. Use WAL where supported, foreign keys, short transactions, and migrations. Keep the database on the device's local filesystem. Do not put an active database on a network share. Since there is no backend, cross-device concurrent writes and automatic shared state are out of scope.

## Backup and restore
- Provide manual backup and restore from the app, including export/import through the platform file picker/share sheet.
- Export a versioned, portable backup package (for example, `.mtnmbackup`) containing a consistent SQLite snapshot and a manifest with app/schema format version, creation time, database identity, and integrity metadata.
- Use SQLite's online backup API or a safe quiesced snapshot; do not copy only the main DB file while WAL is active.
- Validate the database with SQLite integrity checks and verify the package checksum before offering restore.
- Encrypt exported backup packages with authenticated encryption and a user-provided recovery passphrase. Select and document a maintained implementation and password-based key derivation parameters during the technical spike. Do not rely on device-bound OS keys for cross-device decryption.
- Router credentials/API secrets held in OS secure storage are device-bound and are excluded from portable backups. After restore on another device, the owner must reconnect/re-authenticate each router.
- Restore into a temporary database first; validate package, schema compatibility, and database integrity before replacing the active database. Preserve the previous database until the new one is verified.
- Warn before restore that the current device database will be replaced; require explicit confirmation and prevent accidental overwrite.
- A restore is a snapshot replacement, not a merge. If both devices have changed since the last export, the app must not silently combine them; the user must choose the authoritative backup.
- Never report export, import, or restore success until file writing, checksum/authentication, integrity, and final replacement checks complete.
- Document that backup transfer is manual and user-controlled; no cloud account, backend, automatic transfer, or background sync is introduced.

## Data integrity and accounting
Use immutable sale/payment/refund/expense/cash-movement records and explicit correction entries. Store YER amounts as integer minor units with centralized rounding/display. Keep voucher provisioning separate from commercial sale state. Use idempotency keys where operations can be retried. Never report router provisioning as successful without a positive router response. Online-only means no queued sales or deferred router provisioning.

## Security
- Use RouterOS accounts with minimum required permissions; prefer a dedicated application account per router.
- Protect credentials using platform secure storage (Android Keystore, Apple Keychain, Windows Credential Manager/DPAPI, or equivalent supported secure storage).
- Do not store router passwords in plaintext SQLite or logs.
- Connect only to explicitly configured router addresses; use secure transport and certificate validation where supported.
- Warn users that direct connectivity requires reachable router management ports and correct firewall/VPN/LAN configuration.
- Apply app-level roles for local business workflows. Local-only roles do not provide server-enforced isolation against someone with filesystem/device access.
- Audit sensitive router and financial actions locally.
- Treat exported backup files as sensitive business data; require authenticated encryption, avoid logging passphrases, and advise users to store/transfer them through trusted channels.

## MVP
1. Flutter app shell, local SQLite migrations, staff roles, settings, backup/restore.
2. Router registry, secure credential storage, direct connection test, RouterOS version/capability detection.
3. Read-only router dashboard and Hotspot discovery.
4. Hotspot voucher packages, batch generation/provisioning, print/export.
5. YER sales, receipts, cash shifts, refunds, and basic reports.
6. User Manager operations only after compatibility tests.

## Risks and mitigations
- RouterOS/package differences: real v6/v7 compatibility matrix and runtime capability flags.
- Direct network reachability: document LAN/VPN/firewall requirements; show actionable connection errors.
- Credential exposure: OS secure storage, minimum RouterOS permissions, no secrets in logs.
- SQLite/device loss: encrypted portable backups, integrity validation, and restore drills.
- Multi-device divergence: manual snapshot transfer only; show backup creation time and warn that restore replaces rather than merges.
- Duplicate voucher creation after timeout: mark outcome unknown, query router before retrying, and use deterministic voucher identifiers where possible.
- Scope growth: no backend, cloud sync, reseller hierarchy, or full ERP in MVP.

## Open technical questions
- Exact RouterOS minor versions and User Manager package variants.
- Whether target mobile platforms permit required direct API transport in the expected network environments.
- Voucher formats, credentials, profile/limit mapping, and print sizes.
- YER display precision and rounding policy.
- Backup encryption library and KDF parameters; maximum supported backup size and platform file-picker behavior.
- Whether a restore should support only same/newer app schema versions (recommended) or an explicit downgrade path.
- How staff sign-in credentials are handled on restored devices; device-bound authentication factors must be enrolled again.
- Whether the owner requires multi-device concurrent work; this is not included until explicitly approved.

## First milestone acceptance
- App stores local data in SQLite and can create, validate, export, import, and safely restore an encrypted backup.
- A backup exported on one supported device can be imported and restored on another supported device.
- Router secrets are excluded; routers require re-authentication on the destination device.
- The app clearly labels restore as snapshot replacement and does not silently merge divergent databases.
- Owner can register a router and test a direct connection from the app.
- App detects RouterOS version and only exposes verified capabilities.
- Router credentials are protected by platform secure storage.
- Staff roles and local permissions work for the single business.
- No backend service is required for core operation.
