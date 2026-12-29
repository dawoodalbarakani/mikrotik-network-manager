# Delivery Roadmap

## Phase 0 — Discovery and technical spikes
- Confirm target RouterOS minor versions and User Manager package versions.
- Build a compatibility matrix using real or virtual routers.
- Test v6 classic API, v7 REST, and required User Manager operations.
- Choose backend language after evaluating RouterOS client libraries, reliability, and maintenance.
- Confirm deployment, tenancy, currency, and offline requirements.

**Exit:** written compatibility matrix, validated adapter proof-of-concept, and approved MVP scope.

## Phase 1 — Foundation
- Repository conventions, CI, architecture decision records.
- Backend skeleton, database migrations, authentication, roles, audit.
- Flutter shell, navigation, localization (Arabic RTL + English), responsive layouts.
- Router registry and encrypted credential storage.

**Exit:** authenticated user can register a router and run a secure connectivity test.

## Phase 2 — Network and Hotspot MVP
- RouterOS capability detection.
- System health, interfaces, resources, uptime, and basic read-only views.
- Hotspot servers/profiles/users/active sessions.
- Voucher packages and batch generation.
- Provisioning queue, idempotency, status tracking, print/export.

**Exit:** verified Hotspot voucher issuance on supported v6 and v7 test targets.

## Phase 3 — Sales and cashier
- Product catalog and price lists.
- Checkout, payments, receipts, discounts.
- Cashbox and cashier shifts.
- Refunds and daily sales summary.

**Exit:** each sale reconciles with payment and voucher state; shift close is auditable.

## Phase 4 — User Manager and accounting expansion
- Implement only capabilities verified in the compatibility matrix.
- User Manager users/profiles/limitations/sessions.
- Expenses, cash movements, receivables, profit/loss summaries.
- Reconciliation tools and exportable reports.

**Exit:** tested end-to-end User Manager issue/sale workflows for each supported package/version.

## Phase 5 — Production hardening
- Offline queue and conflict handling.
- Backup/restore, monitoring, deployment guides.
- Security review, performance tests, E2E tests.
- Packaging and release pipelines for mobile and desktop.

## Not in MVP unless explicitly approved
- Full ERP/accounting compliance.
- Multi-tenant SaaS billing.
- Automated router configuration beyond defined safe operations.
- Complex network topology discovery and monitoring.
- AI-driven network changes.
