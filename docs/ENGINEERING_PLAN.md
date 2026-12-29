# Engineering Plan — Phase 0

## Goal
Reduce the largest technical and product risks before implementation: RouterOS compatibility, reseller financial rules, and self-hosted operations. Keep this short and evidence-driven; do not scaffold the whole product yet.

## Working rules (Ponytail)
- One modular monolith; no microservices, message broker, plugin framework, or generic repository layer without measured need.
- Standard library and existing dependencies first. Add a dependency only when the RouterOS spike proves it is needed.
- Build only the smallest executable proof for each uncertainty.
- Keep security, authorization, idempotency, and financial invariants.
- Every non-trivial spike leaves one runnable check and a short result note.

## A — RouterOS compatibility spike
1. Agree target versions: at least one v6 minor and one v7 minor.
2. Confirm management access and authentication on isolated test routers.
3. Test connection, identity, health, Hotspot server/profile/user/session reads.
4. Test create/disable Hotspot user using a disposable profile.
5. On v7 compare REST and classic API for required operations; on v6 validate classic API.
6. Inspect User Manager package/version and test available operations only.
7. Test timeout after write and reconcile whether the router applied the operation.

Deliverable: docs/compatibility/ROUTEROS_MATRIX.md with version, package, transport, operation, result, evidence, limitations.

## B — Backend choice
Evaluate one small Go client and one TypeScript client against the same checklist: supported versions/transports, required API coverage, maintenance, license, dependency footprint, TLS/auth, timeout/error behavior, and integration-test ergonomics. Choose one language after the spike. Do not implement both.

Deliverable: docs/adr/0001-backend-language.md with evidence and decision.

## C — Reseller and money rules
Resolve hierarchy depth; prepaid vs credit (recommend prepaid-only for MVP unless credit is essential); stock allocation/return/sale/refund/void transitions; reseller pricing and commissions; YER precision, cash rounding, receipt numbering, and local tax requirements.

Deliverable: docs/decisions/RESELLER_RULES.md and testable ledger invariants.

## D — Self-hosted deployment proof
Run backend + PostgreSQL with Docker Compose on one target Linux host. Verify persistent volume, environment secrets, health/readiness, migrations, backup and restore. Document supported OS/CPU baseline and reverse-proxy/TLS assumptions. Keep router management ports off the public internet.

Deliverable: docs/deployment/SELF_HOSTED_BASELINE.md.

## Minimum repository layout after Phase 0
```text
docs/
  PROJECT_ANALYSIS.md
  ARCHITECTURE.md
  ROADMAP.md
  ENGINEERING_PLAN.md
  compatibility/ROUTEROS_MATRIX.md
  adr/0001-backend-language.md
  decisions/RESELLER_RULES.md
  deployment/SELF_HOSTED_BASELINE.md
```
Do not create placeholder source folders or empty modules.

## Definition of done
- Compatibility matrix contains observed results, not assumptions.
- Backend decision uses repeatable criteria for both candidates.
- Reseller rules define stock/money transitions and authorization boundaries.
- Self-hosted proof can start, persist, back up, restore, and report health.
- Phase 1 is small enough to estimate and test.

## Immediate order
1. Obtain exact RouterOS test versions and User Manager package availability.
2. Run connection/read/write spike.
3. Decide backend language.
4. Lock reseller prepaid/credit and stock rules.
5. Verify Docker Compose backup/restore.
6. Approve Phase 1 foundation scope.

## Deliberately not started
No application source code, database schema, or UI scaffolding yet. Open compatibility and reseller decisions would otherwise cause avoidable rework.
