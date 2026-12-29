# Delivery Roadmap

## Phase 0 — Technical discovery (current next phase)
- Agree exact RouterOS v6/v7 minor versions and User Manager packages.
- Run adapter spike against v6 classic API and v7 REST/classic API.
- Verify required Hotspot and User Manager operations, including timeout/unknown-outcome behavior.
- Compare Go and TypeScript RouterOS client options; choose based on coverage and maintenance.
- Freeze reseller MVP policy: prepaid vs credit, stock allocation, pricing, commission.
- Define YER precision/rounding and receipt requirements.

**Exit:** compatibility matrix, tested adapter proof-of-concept, backend decision record, and MVP scope approval.

## Phase 1 — Self-hosted foundation
- Minimal repository/CI conventions and architecture decision records.
- Modular backend, PostgreSQL migrations, authentication, owner/staff roles, reseller hierarchy, server-side scope authorization, audit.
- Flutter shell, Arabic RTL + English, responsive navigation.
- Router registry and encrypted credential storage.
- Docker Compose deployment, health checks, backup/restore baseline.

**Exit:** owner creates a reseller; cross-reseller access tests pass; router can be securely registered and connection-tested.

## Phase 2 — Network and Hotspot MVP
Capability detection and read-only health; Hotspot discovery; voucher package rules and batch generation; owner-to-reseller allocation; print/export; idempotent provisioning and reconciliation.

**Exit:** verified Hotspot voucher issue and allocation on each supported RouterOS target.

## Phase 3 — Reseller sales and cashier
YER price lists; reseller-scoped catalog; prepaid checkout (credit only if approved); payments, receipts, discounts; cash shifts, refunds, balances, owner reports; immutable stock and money ledger.

**Exit:** sale/payment/stock records reconcile; reseller isolation and shift close are auditable.

## Phase 4 — User Manager and accounting expansion
Only verified User Manager capabilities; users/profiles/limitations/sessions; expenses, receivables, commissions if approved, exportable summaries.

**Exit:** end-to-end tested User Manager workflows for each supported package/version.

## Phase 5 — Production hardening
Security/performance/E2E tests; backup/restore drills; monitoring; upgrade/recovery runbooks; mobile and desktop release pipelines. No offline subsystem in this release.

## Out of MVP
Offline sync; SaaS billing/control plane; full ERP/accounting compliance; arbitrary router scripting; AI-driven network changes; microservices/event streaming.
