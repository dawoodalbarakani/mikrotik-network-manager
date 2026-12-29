# Project Analysis — MikroTik Network Manager

## Product vision
A cross-platform, self-hosted operations and sales system for MikroTik network owners and their reseller/branch network. It manages RouterOS v6/v7, Hotspot and supported User Manager workflows, voucher issuance, sales, cashier operations, and mini-accounting.

## Approved decisions
| Area | Decision | Architectural consequence |
|---|---|---|
| Business model | Reseller | Owner/admin → branch/distributor → reseller/cashier hierarchy with scoped permissions |
| Deployment | Self-hosted | One customer-controlled server installation |
| Currency | YER | Store integer minor units and currency code YER; centralize rounding/display |
| Connectivity | Online-only | No offline sales, voucher queue, or client-side sync |
| Database | SQLite only | SQLite is the sole application database on the server |
| Backup/restore | Required | Safe online backup, validation, retention, and tested restore |

## Users
- Owner/admin: global settings, branches, users, routers, permissions, reports.
- Distributor/branch manager: manages assigned reseller accounts and branch operations.
- Reseller/cashier: sells allocated vouchers, records payments, prints receipts, closes shifts.
- Network operator: manages routers, Hotspot, and supported User Manager operations.
- Accountant: reviews sales, payments, refunds, expenses, cash movements, and balances.

## Core domains
1. Reseller hierarchy and scoped authorization.
2. Router inventory, encrypted credentials, connectivity, and RouterOS capability detection.
3. RouterOS v6/v7 adapters.
4. Hotspot users, profiles, sessions, and voucher issuance.
5. User Manager operations gated by verified package/version capabilities.
6. Voucher generation, allocation, sale, redemption, expiry, void, and reconciliation.
7. YER sales, payments, cashbox shifts, refunds, expenses, and reports.
8. Audit, backup, restore, and operational health.

## Architecture decision
- Clients: Flutter for Android, iOS, Windows, macOS, and Linux.
- Server: one self-hosted modular monolith with an HTTPS API. Router credentials and router operations stay server-side.
- Persistence: SQLite only, on persistent local server storage. No PostgreSQL or secondary database.
- Integration: separate RouterOS v6 classic API and v7 REST/classic API adapters; User Manager capabilities are detected separately.
- Deployment: choose Docker Compose or a native service after a small deployment spike. Database and backups must live outside ephemeral container storage.
- No microservices, message broker, distributed cache, or offline sync in the initial scope.

## SQLite constraints
SQLite fits a modest self-hosted installation with one application service and controlled write concurrency. Enable WAL, foreign keys, a bounded busy timeout, and short transactions. Keep the live database on a local filesystem; do not use a network share for an active WAL database. Start with one backend instance. If sustained concurrent writes or active-active multi-server operation becomes necessary, revisit this decision explicitly.

## Backup and restore
- Support manual and scheduled backups.
- Use SQLite's online backup API or a safe quiesced snapshot; never copy only the main database file while WAL is active.
- Store backups outside the application/container directory with restrictive permissions.
- Record timestamp, app/schema version, size, and checksum; run integrity checks before marking a backup successful.
- Retain validated backups according to a configurable policy.
- Restore procedure: stop writes, preserve current DB, restore selected backup, verify checksum/integrity/schema, restart, and smoke-test critical records.
- Define RPO/RTO before production; support encryption for backups moved off-host.

## Data integrity and accounting
Use immutable sale/payment/refund/expense/cash-movement records and explicit correction entries. Store money as integer minor units with currency YER. Keep voucher provisioning separate from commercial sale state and use idempotency keys. Do not hold a database transaction open during router network calls. Online-only means failed connectivity blocks completion; never report provisioning as successful without router confirmation.

## Security baseline
TLS, encrypted router credentials at rest, no secrets in logs, RBAC and reseller/branch data scoping, audit events for router writes/voucher issue/financial corrections/permission changes/restore, protected backups, per-router command allowlists, and no public exposure of router management ports.

## MVP
1. Self-hosted service, SQLite migrations, authentication, reseller hierarchy, scoped authorization, audit, and backup/restore.
2. Router registry, secure credentials, version/capability detection, read-only dashboard.
3. Hotspot discovery, packages, batch voucher generation/provisioning, print/export.
4. Voucher allocation to branches/resellers, YER checkout, receipts, shifts, reports.
5. User Manager operations only after compatibility tests.
6. Expenses, refunds, and additional accounting reports.

## Risks and mitigations
- RouterOS/package differences: real v6/v7 compatibility matrix and capability flags.
- SQLite write contention: one server instance, WAL, short transactions, load test.
- Backup/data loss: online backup API, checksums, integrity checks, restore drills.
- Reseller data leakage: enforce scope in backend queries and test cross-scope denial.
- Duplicate voucher creation: idempotency keys, unique constraints, reconciliation.
- Online-only dependency: explicit unavailable states and no false offline completion.
- Scope growth: defer SaaS billing, offline sync, microservices, and full ERP.

## Open technical questions
- Exact RouterOS minor versions and User Manager package variants.
- Voucher formats, credentials, profile/limit mapping, allocation rules, commission policy, and print sizes.
- Reseller hierarchy: branch and distributor types, and allowed parent/child relationships.
- YER display precision and rounding policy.
- Backup retention, encryption key recovery, RPO, and RTO.
- Backend language and packaging method after proof-of-concept tests.

## First milestone acceptance
- Owner creates branches/distributors and scoped reseller accounts.
- Cross-reseller access is denied by automated tests.
- Server registers a router and detects version/capabilities.
- SQLite migrations, backup, restore, and integrity verification pass.
- Router data is displayed without exposing credentials.
- Adapter, authorization, and backup/restore failure paths are tested.
