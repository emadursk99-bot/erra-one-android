# ERRA ONE — Backup and Restore v1.0

## Backup tiers
1. Automatic local backup: scheduled and after important milestones, stored separately from the live database where platform storage permits.
2. Encrypted cloud backup: upload when online; retain versioned snapshots.
3. Manual export: Owner-initiated export for controlled external storage.

## Manifest
Each backup includes:
- backup_id and business scope
- created_at and app version
- schema_version
- database snapshot identifier
- file size and cryptographic checksum
- encryption algorithm/key version metadata
- completion status

Never include plaintext encryption keys in the backup.

## Restore safety
1. Require Owner authorization and recent re-authentication.
2. Verify backup integrity, checksum, schema compatibility and decryption.
3. Create a pre-restore safety snapshot.
4. Restore into a staging database, not over the live database.
5. Run integrity checks and business/accounting invariants.
6. Confirm the selected backup scope and timestamp.
7. Activate staged database atomically.
8. Record restore audit event and run post-restore validation.

## Cloud and offline behavior
- Queue cloud backup when offline; show Pending Backup status.
- Do not report backup success until the file is durably stored and verified.
- Retention policy must be configurable and must protect at least the latest known-good snapshots.
- Cloud deletion and retention changes require Owner permission.

## Required tests
- Corrupt file, wrong key, unsupported schema, interrupted upload and interrupted restore.
- Restore on a clean device and restore after an app upgrade.
- Confirm no cross-business data leakage.
- Reconcile stock totals, customer advances and trial balance after restore.
