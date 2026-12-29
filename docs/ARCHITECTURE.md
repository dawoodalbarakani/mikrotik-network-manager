# Initial Architecture

## High-level shape

```text
Flutter apps (Android / iOS / Windows / macOS / Linux)
        |
        | HTTPS + authenticated API
        v
Modular backend
  ├─ Identity & RBAC
  ├─ Router registry
  ├─ RouterOS adapters (v6 API / v7 REST + API)
  ├─ Hotspot service
  ├─ User Manager service
  ├─ Voucher service
  ├─ Sales & accounting service
  ├─ Reporting
  └─ Audit + reconciliation worker
        |
        ├─ PostgreSQL
        └─ RouterOS devices (management network only)
```

## Module boundaries
- Router registry owns router metadata and encrypted connection references.
- RouterOS adapters expose normalized operations and capability metadata; they do not contain business rules.
- Hotspot and User Manager modules own their domain-specific operations.
- Voucher service coordinates package rules, generation, provisioning state, and reconciliation.
- Sales module owns sale, payment, refund, expense, and cashier-shift records.
- Reporting reads normalized domain records; it does not mutate them.
- Audit module records actor, action, target, timestamp, outcome, and safe metadata.

## Router adapter contract (conceptual)
- `connect()`, `detectCapabilities()`, `getSystemIdentity()`, `getHealth()`
- `listHotspotServers()`, `listHotspotProfiles()`, `listHotspotUsers()`, `listActiveSessions()`
- `createHotspotUser()`, `disableHotspotUser()`, `removeHotspotUser()`
- User Manager methods are exposed only when the detected package/version advertises and passes a capability check.
- Every write accepts an idempotency key and returns a structured result; timeouts are treated as unknown outcomes until reconciled.

## Voucher state machine
```text
draft -> queued -> provisioning -> provisioned -> sold -> redeemed/expired
                    |                 |
                    v                 v
                  failed            void/refund (audited)
```
Keep provisioning state separate from commercial sale state. A voucher may be provisioned before sale, or sold before a router is reachable; the UI must make this distinction clear.

## Financial model
Minimum records: Product/Package, Sale, SaleLine, Payment, Refund, Expense, Cashbox, CashboxShift, CashMovement. Store amounts in minor units and currency code. Do not store balances as the only source of truth; derive them from movements and reconcile totals.

## API conventions
- Version the backend API.
- Use typed request/response DTOs and structured error codes.
- Paginate lists and apply server-side authorization to every resource.
- Make writes idempotent where retry is possible.
- Never accept arbitrary RouterOS command strings from ordinary clients.

## Operational requirements
- Structured logs with secret redaction.
- Health/readiness endpoints.
- Database migrations and tested backups.
- Integration test environments for RouterOS v6 and v7.
- CI: formatting, static analysis, unit tests, integration tests, dependency/security checks.
