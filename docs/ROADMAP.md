# Delivery Roadmap — Reseller / Self-hosted / SQLite

## Phase 0 — Technical proof and scope lock
- Confirm RouterOS minor versions and User Manager package variants.
- Test v6 classic API, v7 REST/classic API, and required User Manager operations.
- Run a SQLite concurrency and backup/restore proof on the target host filesystem.
- Confirm reseller hierarchy, voucher allocation, commission policy, YER rounding/display.
- Choose backend language and packaging from the smallest working proof of concept.

**Exit:** compatibility matrix, adapter proof, SQLite backup/restore proof, approved MVP rules.

## Phase 1 — Foundation and access control
- Flutter shell with Arabic RTL and English.
- One self-hosted backend, SQLite migrations, WAL.
- Authentication, owner/admin roles, reseller tree, scoped authorization, audit.
- Router registry and encrypted credential storage.
- On-demand backup, integrity validation, restore procedure.

**Exit:** owner creates reseller accounts; cross-scope tests pass; backup restores successfully.

## Phase 2 — Router and Hotspot
- RouterOS version/capability detection.
- Read-only health and interface views.
- Hotspot servers, profiles, users, active sessions.
- Voucher package setup, batch generation, provisioning, print/export.
- Explicit failed/unknown router operation handling and reconciliation.

**Exit:** voucher provisioning verified on supported v6/v7 targets; retry does not duplicate users.

## Phase 3 — Reseller sales
- Allocate voucher batches to branches/resellers.
- YER checkout, receipts, payments, approved discounts.
- Cashbox, cashier shifts, shift close.
- Reseller and branch sales summaries.
- Commission/settlement only after policy approval.

**Exit:** sale, payment, allocation, and voucher status reconcile; scope tests pass.

## Phase 4 — User Manager and mini-accounting
- Implement only User Manager operations verified by compatibility matrix.
- Expenses, cash movements, refunds, and receivables if required.
- Derived sales/cash reports and export.
- Scheduled backup retention and restore-drill checklist.

**Exit:** User Manager workflows and financial reconciliation pass.

## Phase 5 — Production hardening and releases
- Security review, load tests, operational monitoring.
- Scheduled backups, retention, checksums, restore drills.
- Self-host installation, update, rollback documentation.
- Mobile and desktop packaging/release pipelines.
- Support matrix and troubleshooting guide.

**Exit:** reproducible install, upgrade, restore, and release acceptance.

## Deferred unless explicitly approved
- Offline sales and voucher synchronization.
- Multi-organization SaaS and subscription billing.
- PostgreSQL or any second database.
- Microservices, broker, distributed cache.
- Full ERP/accounting compliance and unrestricted router automation.
