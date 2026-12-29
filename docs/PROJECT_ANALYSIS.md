# Project Analysis — MikroTik Network Manager

## Product vision
A cross-platform operations and small-business management application for independent ISPs, hotspot operators, and resellers. It manages RouterOS v6/v7 devices, creates and administers hotspot access vouchers through Hotspot and User Manager, and records sales and cash movements.

## Users and jobs
- Network owner/admin: connect routers, monitor health, configure service profiles, review revenue and staff activity.
- Network operator: manage subscribers, sessions, packages, voucher batches, and troubleshooting.
- Cashier/reseller: sell vouchers, record payments, print/share receipts, and reconcile a shift.
- Accountant/owner: review sales, expenses, balances, receivables, and profitability.

## Core domains
1. **Router inventory and connectivity** — multiple routers, credentials stored encrypted, connection tests, RouterOS version detection, tags/sites, audit trail.
2. **RouterOS integration** — capability-aware adapters for v6 and v7; classic API and REST where supported; timeouts, retries, rate limits, and safe command allowlists.
3. **Hotspot** — server/profile discovery, local user creation, enable/disable, active sessions, usage/expiry, voucher batch creation and export.
4. **User Manager** — package/version capability detection; users, profiles, limitations, sessions, and voucher provisioning where the installed package/API supports it.
5. **Voucher lifecycle** — product/package mapping, batch generation, unique credentials, status (created/sold/assigned/redeemed/expired/void), print templates, idempotent provisioning, and reconciliation.
6. **Sales and mini-accounting** — products, price lists, sales, discounts, payment methods, expenses, cashbox shifts, refunds, receivables, and reports.
7. **Identity and audit** — roles, least privilege, per-action audit events, and tenant boundaries if multi-company is selected.
8. **Offline operation** — local read cache and queued sales/voucher drafts; router provisioning must show pending/confirmed/failed states and reconcile safely after reconnect.

## Key technical finding
RouterOS v6 and v7 must not be treated as one uniform API. Use a version/capability detection layer and separate adapters. RouterOS v6 commonly relies on the classic RouterOS API; RouterOS v7 adds REST access, while available User Manager operations depend on RouterOS version, package installation, and configuration. Do not promise feature parity until verified against real v6/v7 test routers and the exact User Manager package/API behavior.

## Recommended architecture
- **Clients:** Flutter for Android, iOS, Windows, macOS, and Linux from one UI codebase.
- **Backend:** modular monolith (Go or TypeScript; choose after a small RouterOS library spike) exposing a documented HTTPS API. Keep router credentials and provisioning logic out of clients.
- **Persistence:** PostgreSQL as the authoritative server database; SQLite only for client-side offline cache/queue if needed.
- **Integration boundary:** RouterOS adapter interface with v6 classic-API and v7 REST/classic-API implementations; User Manager capability adapter separated from Hotspot local-user operations.
- **Deployment:** Docker Compose for a small self-hosted server; optional managed hosting later.
- **Design principle:** start with one deployable backend and clear modules, not microservices.

## Data integrity and accounting
Use immutable sale/payment/refund/expense records and explicit correction entries rather than silently overwriting financial history. Store monetary amounts as integer minor units plus ISO currency code. Voucher sale must be atomic locally; router provisioning is an external side effect tracked with an idempotency key and retry/reconciliation state. Avoid claiming a voucher is provisioned until the router confirms it.

## Security baseline
TLS for client/backend traffic; encrypted router credentials at rest; secrets never logged; role-based permissions; audit logs for router writes, voucher issuance, sales, refunds, and permission changes; configurable backup/restore; per-router command allowlists; session timeouts; and no direct public exposure of router management ports.

## MVP recommendation
1. Router connection registry, secure credential handling, RouterOS version/capability detection.
2. Read-only router dashboard and basic Hotspot discovery.
3. Voucher package setup and Hotspot voucher batch issue with print/export.
4. Sales checkout, payment receipt, cashier shift, and daily summary.
5. User Manager adapter after compatibility tests establish supported v6/v7 workflows.
6. Offline queue, advanced reports, expenses, and multi-company after core reliability.

## Risks and mitigations
- **API/package differences:** test matrix with physical/virtual v6 and v7 routers; feature flags per capability.
- **Duplicate voucher creation:** idempotency keys, unique constraints, and reconciliation jobs.
- **Accounting mismatch:** immutable ledger events, shift close/reconciliation, and testable totals.
- **Offline conflicts:** queue only safe operations; make router writes explicit and reconcilable.
- **Credential exposure:** backend-mediated router access and encrypted secrets.
- **Scope growth:** keep MVP focused; defer multi-tenancy, complex accounting, and advanced network automation.

## Decisions still required
- Single operator vs multi-company SaaS.
- Exact supported RouterOS minor versions and User Manager package versions.
- Required voucher formats, username/password rules, profile/limit mapping, and print sizes.
- Supported currencies, tax/VAT rules, and accounting depth.
- Offline requirements and whether local-only deployments are mandatory.
- Hosting model, user roles, and backup expectations.

## Acceptance criteria for the first milestone
- A user can securely register a router and test connectivity.
- The app detects RouterOS version and exposes only verified capabilities.
- Read-only router data is displayed without exposing credentials.
- Automated tests cover adapter behavior, authorization, and failure handling.
- No sales or voucher operation is reported as complete without durable local state and an explicit external provisioning result.
