# Engineering Plan — Next Stage (Phase 0)

## Objective
Resolve the few technical unknowns that could invalidate the approved architecture before implementation begins. Do not build production modules in this phase.

## Workstream A — RouterOS compatibility spike
1. Prepare a test matrix with at least one RouterOS v6 target and one RouterOS v7 target.
2. Verify secure connection, identity/version detection, system health, Hotspot server/profile/user/session reads.
3. Verify create/disable Hotspot user operations and behavior after timeout or connection loss.
4. Identify exact User Manager package/version combinations and test only documented, available operations.
5. Record each capability as supported, unsupported, or unverified per target; do not infer parity.

**Deliverable:** docs/ROUTEROS_COMPATIBILITY.md with versions, test evidence, limitations, and adapter decisions.

**Acceptance:** all MVP Hotspot operations have repeatable test evidence on at least one v6 and one v7 target; ambiguous write outcomes are safely classified as unknown and reconciled before retry.

## Workstream B — SQLite and recovery spike
1. Run the database on the intended local filesystem with WAL and foreign keys enabled.
2. Exercise concurrent reads and representative short writes from one backend instance.
3. Implement a minimal migration and schema-version check.
4. Run SQLite online backup while reads/writes occur; validate the backup using integrity_check and checksum.
5. Restore into a clean location and verify schema plus representative records.
6. Document file permissions, backup location, retention, and encryption-key recovery.

**Deliverable:** docs/SQLITE_OPERATIONS.md with tested commands/procedures and measured limits.

**Acceptance:** backup and restore are repeatable; corrupted/incomplete backups are rejected; restore does not overwrite the current DB before validation.

## Workstream C — Reseller and money rules
1. Confirm allowed hierarchy types and transitions (owner → branch/distributor → reseller).
2. Define which roles can create children, allocate vouchers, view sales, refund, and close shifts.
3. Define voucher ownership/transfer and whether stock allocation is a reservation or a completed transfer.
4. Decide commission/settlement policy or explicitly defer it from MVP.
5. Confirm YER precision, rounding, and receipt numbering scope.

**Deliverable:** docs/RESELLER_RULES.md with a role/action matrix and state transitions.

**Acceptance:** every financial and voucher operation has an owner, permitted scope, and auditable state transition.

## Workstream D — Backend and deployment selection
Build only the smallest vertical proof: authenticated API endpoint, SQLite migration, one router read, configuration/secrets loading, and self-host start/stop.
Compare candidate backend stacks against:
- RouterOS v6/v7 client reliability and maintenance.
- SQLite support and migration ergonomics.
- Cross-platform deployment and operational simplicity.
- Testability, security updates, and team familiarity.

**Deliverable:** docs/ADR-001-BACKEND-AND-DEPLOYMENT.md.

**Acceptance:** one stack is selected based on a runnable proof, not preference alone. Keep a single backend process and SQLite.

## Suggested execution order
1. Start with RouterOS and SQLite spikes in parallel.
2. Resolve reseller and YER rules while those spikes run.
3. Build the tiny vertical backend proof and select deployment.
4. Review the evidence and freeze Phase 1 scope.

## Phase 0 exit checklist
- [ ] RouterOS v6/v7 compatibility matrix completed.
- [ ] User Manager support boundaries documented.
- [ ] SQLite WAL, backup, integrity check, and restore demonstrated.
- [ ] Reseller hierarchy and role/action matrix approved.
- [ ] Voucher allocation and commission rules resolved or explicitly deferred.
- [ ] YER precision/rounding and receipt numbering decided.
- [ ] Backend/deployment ADR accepted.
- [ ] Phase 1 acceptance criteria and test plan ready.

## Ponytail guardrails
- One backend, one SQLite database, one deployable unit.
- No offline queue, broker, cache, microservices, plugin framework, or generic workflow engine.
- Prefer standard library and already selected dependencies.
- Add abstractions only when v6/v7 behavior genuinely differs.
- Keep each spike disposable; do not turn proof code into production scaffolding without review.
