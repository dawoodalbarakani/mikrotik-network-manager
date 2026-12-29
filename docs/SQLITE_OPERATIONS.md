# SQLite Operations and Portable Backup Specification

## Scope and invariants
- One SQLite database per application installation.
- The application connects directly to MikroTik routers; no backend or transfer server is involved.
- Cross-device continuity is user-initiated file export/import only.
- A restore replaces the destination database with one point-in-time snapshot. It never merges two databases.
- Router credentials and API secrets remain in device-specific OS secure storage and are never part of the portable backup.

## Backup package (proposed)
- Extension: `.mtnmbackup`.
- Container format: versioned archive with a manifest and one SQLite snapshot payload.
- Manifest fields: format_version, app_version, schema_version, created_at_utc, database_id, payload_size, payload_checksum, encryption_algorithm, and kdf_identifier/parameters.
- The checksum is calculated over the plaintext SQLite snapshot and verified after authenticated decryption.
- The package is encrypted as a whole using a maintained authenticated-encryption implementation. A recovery passphrase is supplied by the user and used with a memory-hard password KDF. The exact cipher/KDF library and parameters are selected only after checking Flutter platform support, maintenance, and performance on target devices.
- Do not invent a proprietary cryptographic format. Version the envelope and document byte encoding, nonce/salt sizes, authentication-tag handling, and KDF parameters in the implementation ADR.

## Export procedure
1. Require owner/admin authorization and explain that the output contains business data.
2. Create a consistent SQLite snapshot using the online backup API, or close/quiesce writers and safely checkpoint WAL before snapshotting.
3. Run `PRAGMA integrity_check` and required foreign-key/domain consistency checks on the snapshot.
4. Build the manifest and calculate the payload checksum.
5. Encrypt and authenticate the package using the user's recovery passphrase.
6. Write to a temporary destination file, flush/close it, then finalize the selected file. Avoid leaving partial exports after cancellation or failure.
7. Re-open and verify the resulting package where practical before showing success.
8. Provide the user with a reminder to store the recovery passphrase separately from the backup file.

## Import and restore procedure
1. Require owner/admin authorization and select a file through the platform file picker.
2. Validate package structure and supported format version before allocating large buffers.
3. Request the recovery passphrase. Decrypt/authenticate before trusting manifest or database contents.
4. Reject wrong passphrases, authentication failures, truncated files, malformed manifests, checksum mismatches, unsupported formats, and incompatible schema versions.
5. Enforce reasonable file-size/resource limits and never extract untrusted archive paths to arbitrary locations.
6. Restore to a new temporary database file in the app's private data directory.
7. Run SQLite integrity checks, foreign-key checks, schema validation, and application-level invariants.
8. Show backup creation time, source app/schema version, and the destination's current data state.
9. Warn explicitly: “Restore replaces the current database on this device. It does not merge records.”
10. Require a second explicit confirmation. Close DB handles and preserve the previous DB until the new DB is verified.
11. Replace atomically where supported. If replacement fails, restore the preserved prior DB and keep the app usable.
12. Reopen the restored DB, verify expected schema and key records, then report success.
13. Ask the user to reconnect each router because credentials are not included in the backup.

## Device and platform behavior
- Use native/platform file picker and share-sheet integrations; the backup remains an ordinary user-controlled file.
- Test Android scoped storage and content URIs, iOS document picker/files provider behavior, and desktop file paths/permissions.
- Do not assume a file URI is a durable filesystem path. Copy selected input into app-controlled temporary storage before processing.
- Keep temporary plaintext snapshots private, delete them on success/failure, and avoid exposing them to other apps.
- Do not use cloud APIs or automatic background transfer. Users may choose their own trusted transfer method outside the app.
- Secure storage is not portable: router secrets must be entered again on a destination device.

## Failure handling
- Export failure: remove incomplete temporary output and leave the source database untouched.
- Import/decryption failure: leave the active database untouched.
- Integrity/schema failure: reject the candidate database and preserve the active database.
- Replacement failure: restore the prior database and surface a recoverable error.
- App termination during restore: startup recovery logic must detect staged/previous DB files and complete rollback or safe recovery before opening the database.
- Low storage: check available space before snapshot/decryption and provide a clear non-destructive error.

## Required tests
### Database and format
- Snapshot correctness while WAL is enabled and writes are active.
- Empty, small, and representative large databases.
- Manifest parsing, format-version compatibility, checksum mismatch, and truncated package.
- Correct/wrong passphrase, tampering, and authentication-tag failure.
- Unsupported newer schema and supported forward migration.
- Corrupt SQLite payload and foreign-key/domain invariant violations.

### Restore safety
- Successful restore replaces destination contents exactly with the selected snapshot.
- Restore never merges records from the prior destination database.
- Cancel and every failure path leave the active database usable and unchanged.
- Simulated process termination at each staging/replacement step recovers safely.
- Duplicate restore requests are prevented while one restore is running.

### Cross-platform
- Android, iOS, Windows, macOS, and Linux file selection/export where those targets are supported.
- Large-file handling, permission denial, provider cancellation, low storage, and inaccessible/removable locations.
- Backup produced on one supported platform restores on another supported platform.

## Acceptance criteria
- A user can export an encrypted backup from device A, transfer it manually, and restore it on device B without a server.
- A valid restore is a snapshot replacement and is clearly described as such.
- Invalid, tampered, incompatible, or corrupt backups cannot replace the active database.
- Router secrets never appear in the package and are re-entered on the destination device.
- Tests demonstrate safe recovery from interrupted restore and file-system failures.
