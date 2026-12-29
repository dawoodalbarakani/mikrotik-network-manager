# Engineering Plan — Phase 0 (Direct App-to-Router)

## Objective
Prove the direct connection model and local persistence before implementing product modules. No backend service is part of this plan.

## Workstream A — RouterOS compatibility
1. Test direct connectivity from Android, iOS, Windows, macOS, and Linux targets as applicable.
2. Verify v6 classic API and v7 REST/classic API connection, TLS behavior, authentication, and disconnect handling.
3. Verify read-only system and Hotspot operations.
4. Verify create/disable Hotspot user operations and timeout ambiguity.
5. Identify exact User Manager package/version combinations; document unsupported or unverified features.

**Deliverable:** docs/ROUTEROS_COMPATIBILITY.md.

**Acceptance:** tested capability matrix per RouterOS version and client platform; safe handling of unknown write outcomes.

## Workstream B — SQLite and local backup
1. Create a minimal local schema and migration mechanism.
2. Verify foreign keys, WAL behavior, and transactions on target platforms.
3. Implement backup to a user-selected location using SQLite's safe backup mechanism.
4. Validate integrity and checksum before reporting success.
5. Restore to a temporary DB and validate before replacing the active DB.

**Deliverable:** docs/SQLITE_OPERATIONS.md.

**Acceptance:** repeatable backup/restore and rejection of corrupted or incompatible backups.

## Workstream C — Local security
1. Verify platform secure storage for router secrets.
2. Keep passwords out of SQLite, logs, and backup metadata.
3. Define local owner/staff roles and permission checks.
4. Document direct router access requirements and recommend least-privilege RouterOS accounts.

**Deliverable:** docs/LOCAL_SECURITY.md.

**Acceptance:** secrets are stored only in platform secure storage and local permission boundaries have tests.

## Workstream D — Minimal technology proof
Build a disposable vertical proof in Flutter: app screen → direct router connection → read router identity → save non-secret router metadata in SQLite → backup and restore.
Do not add a backend, sync engine, or dependency-heavy abstraction.

**Deliverable:** docs/ADR-001-CLIENT-STACK.md with platform and package choices based on the proof.

## Execution order
1. Run direct RouterOS and SQLite/secure-storage spikes.
2. Verify platform network constraints.
3. Record the RouterOS support matrix and SQLite recovery evidence.
4. Freeze Phase 1 scope.

## Phase 0 exit checklist
- [ ] Direct v6/v7 connection proven from target clients.
- [ ] Hotspot read/write compatibility documented.
- [ ] User Manager boundaries documented.
- [ ] SQLite migrations, backup, integrity check, and restore demonstrated.
- [ ] Router secrets stored in OS secure storage.
- [ ] YER precision and voucher formats confirmed.
- [ ] No backend dependency in the vertical proof.

## Ponytail constraints
- One Flutter app, one local SQLite DB, direct router calls.
- No backend, microservices, message broker, cache, sync engine, or plugin framework.
- Prefer platform APIs and existing dependencies.
- Add adapter separation only where RouterOS v6/v7 actually differ.
- Keep proof code disposable; promote only tested minimums.
