# Delivery Roadmap — Single Business / Direct Router / SQLite

## Phase 0 — Prove direct connectivity and local storage
- Verify direct app-to-router connectivity from target platforms.
- Test RouterOS v6 classic API and RouterOS v7 REST/classic API.
- Confirm Hotspot read/write operations and User Manager package boundaries.
- Test SQLite migrations, consistent backup snapshots, integrity validation, encrypted export/import, restore rollback, and platform file access.
- Confirm portable backups can be restored on a second supported device without a backend.
- Confirm RouterOS credentials remain device-bound and are re-entered after cross-device restore.
- Confirm YER precision/rounding and voucher formats.

**Exit:** compatibility matrix, direct connection proof on target platforms, and a verified encrypted cross-device backup/restore drill.

## Phase 1 — App foundation
- Flutter app shell with Arabic RTL and English.
- Local SQLite schema and migrations.
- Owner/staff roles and local audit.
- Router registry and OS secure credential storage.
- Manual backup/restore: encrypted portable package, file picker/share sheet, checksum/authentication, schema compatibility check, safe replacement, and recovery path.
- Clear UI warning that restore replaces the current local database and never merges records.

**Exit:** app runs without any backend, can securely test a router connection, and can move a validated snapshot between two devices by manual file transfer.

## Phase 2 — Router and Hotspot
- RouterOS version/capability detection.
- Read-only health and interface views.
- Hotspot servers, profiles, users, active sessions.
- Voucher packages, batch generation, provisioning, print/export.
- Unknown write outcome and safe retry/reconciliation.

**Exit:** Hotspot voucher workflows verified on supported v6/v7 devices from the app directly.

## Phase 3 — Sales and cashier
- YER checkout, receipts, payments, discounts if required.
- Cashbox and cashier shifts.
- Refunds and daily summaries.
- Local expense and cash movement records.

**Exit:** sale/payment/voucher states reconcile and local audit is complete.

## Phase 4 — User Manager
- Add only operations verified against exact package/version combinations.
- User Manager users, profiles, limitations, and sessions as supported.
- Exportable operational reports.

**Exit:** tested User Manager flows on each declared supported target.

## Phase 5 — Release hardening
- Platform secure-storage and network security review.
- Cross-device backup/restore drills, tamper/corruption tests, and rollback tests.
- Mobile/desktop packaging, signing, update and rollback.
- Installation and router firewall/VPN setup documentation.
- Supported RouterOS/platform matrix.

**Exit:** reproducible installation and verified direct router workflows.

## Deferred unless explicitly approved
- Backend/cloud service.
- Multi-device live synchronization or shared database.
- Reseller/distributor hierarchy.
- Offline queue and background sync.
- PostgreSQL, microservices, broker, or distributed cache.
- Full ERP/accounting compliance.
