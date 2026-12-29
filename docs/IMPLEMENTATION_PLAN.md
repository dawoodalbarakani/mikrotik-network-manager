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

## Workstream B — SQLite and cross-device backup
1. Create a minimal local schema and migration mechanism.
2. Verify foreign keys, WAL behavior, and transactions on target platforms.
3. Implement a consistent snapshot using SQLite's online backup API or a safe quiesced snapshot.
4. Define a versioned portable backup package containing the snapshot and manifest (format/app/schema versions, UTC creation time, database identity, checksum, and size).
5. Select a maintained Flutter-compatible authenticated-encryption implementation and password-based KDF; document parameters and recovery-passphrase UX.
6. Exclude RouterOS credentials and all other device-bound secure-storage secrets from the backup.
7. Export through platform file picker/share APIs; import from a user-selected file on another device.
8. Validate package format, passphrase/authentication, checksum, schema compatibility, and SQLite integrity before restore.
9. Restore into a temporary DB; preserve the active DB; confirm replacement with the owner; replace safely and verify rollback behavior.
10. Run a two-device transfer drill and document that restore replaces a snapshot and never merges divergent local databases.

**Deliverable:** docs/SQLITE_OPERATIONS.md, including the portable backup format and platform-specific file handling.

**Acceptance:** an encrypted backup created on one supported device is manually transferred and restored on a second supported device; tampered, truncated, wrong-passphrase, corrupt, and incompatible backups are rejected without damaging the active DB.

## Workstream C — Local security
1. Verify platform secure storage for router secrets.
2. Keep passwords out of SQLite, logs, backup contents, and backup metadata.
3. Define local owner/staff roles and permission checks.
4. Document direct router access requirements and recommend least-privilege RouterOS accounts.
5. Treat exported backup packages as sensitive business data; never log recovery passphrases or key material.

**Deliverable:** docs/LOCAL_SECURITY.md.

**Acceptance:** secrets are stored only in platform secure storage and local permission boundaries have tests; exported backups are authenticated-encrypted.

## Workstream D — Minimal technology proof
Build a disposable vertical proof in Flutter: app screen → direct router connection → read router identity → save non-secret router metadata in SQLite → create encrypted backup → export file → import on a second device → validate and restore → reconnect router credentials.
Do not add a backend, sync engine, or dependency-heavy abstraction.

**Deliverable:** docs/ADR-001-CLIENT-STACK.md with platform and package choices based on the proof.

## Execution order
1. Run direct RouterOS and SQLite/secure-storage spikes.
2. Verify platform network constraints and file picker/export behavior.
3. Verify portable encryption/decryption and the two-device restore drill.
4. Record the RouterOS support matrix and SQLite recovery evidence.
5. Freeze Phase 1 scope.

## Phase 0 exit checklist
- [ ] Direct v6/v7 connection proven from target clients.
- [ ] Hotspot read/write compatibility documented.
- [ ] User Manager boundaries documented.
- [ ] SQLite migrations and consistent snapshots demonstrated.
- [ ] Encrypted backup export/import and integrity checks demonstrated.
- [ ] Cross-device restore and rollback demonstrated; no silent merge.
- [ ] Router secrets remain device-bound and are re-entered after restore.
- [ ] YER precision and voucher formats confirmed.
- [ ] No backend dependency in the vertical proof.

## Ponytail constraints
- One Flutter app, one local SQLite DB per installation, direct router calls.
- Manual encrypted backup file transfer only; no cloud sync or shared live DB.
- No backend, microservices, message broker, cache, sync engine, or plugin framework.
- Prefer platform APIs and existing dependencies.
- Add adapter separation only where RouterOS v6/v7 actually differ.
- Keep proof code disposable; promote only tested minimums.
