# Project Analysis — MikroTik Network Manager

## Product vision
A self-hosted, cross-platform operations and sales system for MikroTik network owners and reseller/distributor networks. It manages RouterOS v6/v7, Hotspot and supported User Manager workflows, voucher inventory, reseller sales, and a focused cash/accounting ledger.

## Confirmed product decisions
- **Operating model:** reseller hierarchy — one network owner/operator manages distributors, branches, and reseller accounts with delegated access and scoped data.
- **Deployment:** self-hosted; the customer operates the server and database in their environment.
- **Currency:** YER only in the initial release. Store integer monetary units with ISO currency code and explicit precision; define cash rounding before checkout.
- **Connectivity:** online-only. No offline sales queue, local voucher issuance, or synchronization engine in the initial scope.
- **Platforms:** Flutter clients for Android, iOS, Windows, macOS, and Linux, subject to packaging validation.

## Users
- Network owner/admin: routers, reseller hierarchy, packages, pricing, permissions, consolidated reports.
- Operator: router monitoring, Hotspot/User Manager operations, troubleshooting.
- Distributor/reseller: assigned stock, voucher sales, permitted payments, own balances.
- Cashier: checkout, receipts, cash shifts.
- Accountant: sales, payments, refunds, expenses, reseller balances, audit history.

## Core domains
1. Identity and reseller hierarchy with scoped permissions.
2. Router inventory, encrypted credentials, connection tests, version/capability detection.
3. RouterOS v6/v7 adapters: classic API and REST where supported.
4. Hotspot discovery, users, sessions, packages, voucher creation.
5. User Manager operations gated by exact package/version capability checks.
6. Voucher lifecycle, stock allocation, idempotent provisioning, reconciliation.
7. YER sales, payments, refunds, expenses, cashboxes/shifts, receivables, reporting.
8. Audit and reseller-scoped reporting.

## Reseller model rules
- Each reseller belongs to one parent in a tree rooted at the network owner; prevent cycles and cross-tree access.
- A reseller sees only its own transactions, assigned voucher stock, and permitted descendants. Owner/admin sees the full tree.
- Stock allocation and balance transfers are explicit ledger events, never silent edits.
- Decide prepaid vs credit sales before financial implementation. Phase 0 recommends prepaid-only for MVP unless credit is a launch requirement.
- Enforce scope server-side on every query and mutation; UI filtering is not security.

## Key technical finding
RouterOS v6 and v7 are not one uniform API. v6 commonly relies on classic RouterOS API; v7 adds REST. User Manager operations depend on exact minor version, installed package, and configuration. Do not promise parity until verified against real or virtual targets.

## Recommended architecture
- Flutter clients across mobile and desktop.
- One modular monolith with documented HTTPS API; choose Go or TypeScript after a short RouterOS library spike.
- PostgreSQL authoritative database; no client database or offline queue in online-only MVP.
- Separate v6 classic-API and v7 REST/classic-API adapters; separate User Manager capability detection from Hotspot local-user operations.
- Docker Compose self-hosted deployment with backup/restore and upgrade documentation.
- No microservices or speculative abstraction.

## Data integrity and accounting
Use immutable sale/payment/refund/expense/stock-transfer/commission records and correction entries. Store integer monetary units plus ISO currency code and configured precision. Router provisioning is an external side effect tracked with an idempotency key and reconciliation state. Never claim provisioning succeeded until the router confirms it.

## Security baseline
TLS; encrypted router credentials at rest; secret redaction; role and reseller-scope authorization; audit for router writes, voucher issuance, allocations, sales, refunds, and permission changes; backups; per-router command allowlists; session expiry; no public router management ports.

## MVP
1. Self-hosted backend, authentication, owner/staff roles, reseller hierarchy, audit.
2. Router registry, secure connectivity, version/capability detection, read-only dashboard.
3. Hotspot discovery, package setup, voucher batch issue, reseller allocation, print/export.
4. Reseller-scoped sales, YER payments, receipts, cash shifts, owner consolidation.
5. User Manager only after compatibility tests.
6. Expenses and deeper accounting after sales/stock ledger reconciliation.

## Risks
- API/package differences: compatibility matrix and capability flags.
- Duplicate vouchers: idempotency, unique constraints, reconciliation.
- Reseller data leakage: server-side scope checks and cross-reseller tests.
- Accounting mismatch: immutable ledger and reconciliation.
- Router unavailable: explicit pending/failed/unknown states.
- Self-hosted operations: health checks, backup/restore, migrations.
- Scope growth: no offline mode, SaaS billing, full ERP, or arbitrary router automation in MVP.

## Open decisions
Exact RouterOS and User Manager versions; prepaid vs credit; voucher format and print sizes; reseller pricing/commission; YER precision/rounding and receipt/tax requirements; supported server OS/CPU; remote-access policy.

## First milestone acceptance
Owner creates a reseller; cross-reseller access tests pass; operator registers a router and detects capabilities; read-only data is displayed without credentials; sales/voucher actions require durable state and explicit provisioning result.
