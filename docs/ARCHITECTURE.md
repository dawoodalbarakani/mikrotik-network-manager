# Initial Architecture

## High-level shape
```text
Flutter clients (Android / iOS / Windows / macOS / Linux)
        | HTTPS + authenticated API
        v
Self-hosted modular monolith
  - Identity, roles & reseller scope
  - Reseller accounts & ledger
  - Router registry
  - RouterOS adapters (v6 classic API / v7 REST + API)
  - Hotspot / User Manager (capability-gated)
  - Voucher inventory & provisioning
  - Sales, payments & cash shifts (YER)
  - Reporting / Audit / reconciliation
        |
        +-- PostgreSQL
        +-- RouterOS devices on controlled management network
```

## Deployment
One backend process and PostgreSQL via Docker Compose. A reverse proxy terminates TLS; router management ports remain private. No offline client database, sync worker, or SaaS control plane in MVP. Include health/readiness, persistent volumes, environment-based secrets, backup/restore, and documented upgrades.

## Module boundaries
- Identity: users, sessions, roles, authentication.
- Reseller: hierarchy, assignments, scoped access.
- Ledger: immutable money and stock movements; balances are derived.
- Router registry: metadata and encrypted connection references.
- RouterOS adapters: normalized protocol operations and capabilities, no business rules.
- Hotspot and User Manager: separate domain operations.
- Voucher: generation, stock ownership, provisioning, reconciliation.
- Sales: sale, payment, refund, cash shift.
- Reporting: read-only projections.
- Audit: actor, action, target, timestamp, outcome, redacted metadata.

## Reseller authorization
Scope every business record to an owner and, where relevant, reseller. Derive scope server-side from the authenticated principal. Apply checks in service/repository queries and test direct-object-ID access across sibling resellers. UI is not the security boundary.

## Router adapter contract (conceptual)
- connect, detectCapabilities, getSystemIdentity, getHealth
- listHotspotServers, listHotspotProfiles, listHotspotUsers, listActiveSessions
- createHotspotUser, disableHotspotUser, removeHotspotUser
- User Manager operations only when detected package/version passes compatibility checks.
- Every write has an idempotency key and structured result. Timeout after write means unknown outcome until reconciled.
- No arbitrary RouterOS command execution for ordinary clients.

## Voucher and stock lifecycle
Separate stock ownership, router provisioning, and commercial sale status.
```text
generated -> owner available -> allocated to reseller -> sold -> redeemed/expired
                   |                    |
                   v                    v
                 voided             returned/reconciled
```
Provisioning state is separate: not_required, pending, provisioning, provisioned, failed, unknown. Allocation, sale, refund, and return create auditable ledger events.

## Financial model
Minimum records: Product/Package, ResellerAccount, StockMovement, Sale, SaleLine, Payment, Refund, Expense, Cashbox, CashboxShift, CashMovement, and optional CommissionEntry. Amounts are integer units with ISO currency YER and explicit precision/rounding policy. Derive balances from movements.

## API and operations
Version API; typed DTOs and stable error codes; pagination; authorization per resource; idempotent retryable writes; explicit provisioning states; server-side credentials and log redaction. Test domain rules, ledger invariants, reseller scope, PostgreSQL constraints, and RouterOS compatibility. CI runs formatting, static analysis, tests, and dependency/security checks.
