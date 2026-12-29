# Architecture — Reseller / Self-hosted / SQLite

## System shape

    Flutter clients (Android / iOS / Windows / macOS / Linux)
                         |
                     HTTPS API
                         |
              One self-hosted backend
       +-----------------------------------+
       | Identity + reseller hierarchy    |
       | Router registry + capabilities   |
       | Hotspot / User Manager adapters  |
       | Voucher lifecycle                |
       | Sales / cashbox / mini-accounting|
       | Reports + audit + backup service |
       +-----------------------------------+
                         |
                  SQLite (one DB)
                         |
                  RouterOS v6 / v7

## Deployment and persistence
- SQLite is the only database. The server owns the database file; clients use the backend API.
- Keep the database on persistent local disk. In containers, mount a durable volume.
- Enable WAL, foreign keys, bounded busy timeout, and short transactions.
- Start with one backend instance and one controlled writer path.
- Do not add PostgreSQL, Redis, a message broker, or a second database.

## Modules
- Identity and organization: users, roles, owner/branch/distributor/reseller hierarchy.
- Authorization: centralized permission checks and mandatory reseller scope on every read/write.
- Router registry: metadata and encrypted credential references.
- RouterOS adapters: normalized operations and capability metadata, without business rules.
- Hotspot: local user, profile, and session operations.
- User Manager: separately gated by exact package/version capability checks.
- Voucher: package rules, generation, allocation, provisioning, and reconciliation.
- Sales: sales, payments, refunds, cashbox, shifts, and approved commission/settlement rules.
- Accounting: expenses and cash movements; reports derived from records.
- Backup: online SQLite backup, validation, retention, restore.
- Audit: actor, organization/reseller scope, action, target, timestamp, outcome, and redacted metadata.

## Reseller data model
Use a simple parent-child tree:
- organizations: the installation owner/business.
- reseller_accounts: id, nullable parent_id, type (branch/distributor/reseller), name, status.
- users: login identity.
- user_reseller_roles: user membership and role per account.
- Business records carry organization_id and, where applicable, reseller_account_id.

One self-hosted installation is one organization; the reseller tree is not SaaS multi-tenancy. Enforce allowed parent/child types in the service. Add a closure table only if query performance proves it necessary.

## Router adapter contract
- connect(), detectCapabilities(), getSystemIdentity(), getHealth()
- listHotspotServers(), listHotspotProfiles(), listHotspotUsers(), listActiveSessions()
- createHotspotUser(), disableHotspotUser(), removeHotspotUser()
- Expose User Manager methods only when the exact package/version passes a live capability check.
- Writes use idempotency keys. A timeout is an unknown outcome until reconciled.

## Voucher and sale state
Provisioning: draft → provisioning → provisioned | failed | unknown.
Commercial: available → allocated → sold → redeemed/expired, with audited void/refund corrections.
Do not merge provisioning and sale status. Online-only means there is no offline sales queue. Failed connectivity blocks completion and presents retry/reconcile status.

## SQLite integrity
- Use explicit migrations and a schema-version table.
- Enable PRAGMA foreign_keys=ON per connection and WAL for normal operation.
- Store timestamps in UTC in one documented format.
- Store money as integer minor units with currency YER; centralize formatting and rounding.
- Add unique constraints for voucher credentials, idempotency keys, and scoped receipt numbers.
- Never hold a DB transaction open while waiting for a router call.
- Persist an operation record, call the router outside the transaction, then persist confirmed/failed/unknown outcome in a short transaction.

## Backup and restore
1. Use SQLite online backup API, or briefly quiesce writes for a safe snapshot.
2. Write to a temporary file, close it, run PRAGMA integrity_check, calculate checksum, then atomically rename.
3. Record creation time, app version, schema version, size, checksum, and completion status.
4. Apply retention only after a new backup validates.
5. Restore as an explicit admin operation: stop writes, preserve current DB, restore selected backup, verify checksum/integrity/schema, restart, and smoke-test.
6. Test scheduled backups and restore drills. Never report success before validation passes.

## Security
TLS; encrypt router credentials with an application-managed key stored outside the DB; document key backup/recovery; restrict DB and backup file permissions; optionally encrypt off-host backups; enforce resource-level reseller scope; never accept arbitrary RouterOS command strings; audit router writes, voucher issue/void, financial corrections, permission changes, and backup/restore.

## API and operations
Versioned HTTPS API, typed DTOs, structured errors, pagination, and idempotent writes. Health/readiness checks must not expose secrets. CI covers formatting, static checks, unit tests, authorization boundaries, SQLite migrations/backup tests, and RouterOS adapter contracts.

## Explicit non-goals
No offline mode/sync, PostgreSQL, microservices, multi-organization SaaS, distributed cache, message broker, or arbitrary router scripting in the initial release.
