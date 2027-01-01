# ERRA ONE — Offline Sync and Conflict Rules v1.0

## Local-first workflow
1. Validate user permission and business membership locally using the latest signed permission snapshot.
2. Write business transaction and an outbox operation in one local database transaction.
3. Show the saved local state immediately with a clear Pending Sync indicator.
4. When online, send operations with stable operation_id and idempotency key.
5. Server validates identity, membership, permission, business scope and business rules.
6. Server stores accepted operation and returns canonical version/result.
7. Client marks the outbox item acknowledged and applies the canonical response.

## Required operation envelope
- operation_id (UUID)
- business_id
- device_id
- actor_user_id
- entity_type and entity_id
- operation_type
- payload and payload_hash
- client_created_at
- local_sequence
- base_server_version (when known)
- sync_state and retry_count

## Idempotency
- Server keeps a unique record for each operation_id.
- Repeating the same operation_id returns the original result.
- Reusing an operation_id with a different payload hash is rejected and audited.
- Financial posting and payment capture must be idempotent.

## Conflict policy
- Descriptive fields: field-level conflict review may be offered.
- Product price changes: preserve both versions and require a policy-based resolution.
- Stock, FIFO allocation, payment, invoice posting, refund and accounting entries: never resolve by last-write-wins.
- Server validates stock availability and accounting invariants at commit.
- Conflicts requiring human action enter a review queue; no silent data loss.

## Stock transfer
- Approval reserves source quantity.
- Dispatch records custody/in-transit state.
- Destination stock remains unavailable during transit and inspection.
- Receipt confirmation records accepted quantity and condition.
- Differences create discrepancy case; Owner or authorized reviewer resolves it with an auditable adjustment.

## Offline security
- Local database encrypted where supported; protect keys with Android Keystore.
- Cache only the minimum user/business data needed.
- If permission snapshot expires or user is revoked, block sensitive offline actions until revalidation.
- Clearly label unsynced data and last successful sync time.

## Operational monitoring
Track pending count, oldest pending age, failures, retry schedule and last successful sync.
Use bounded exponential backoff with jitter. Provide manual retry and conflict review UI.
