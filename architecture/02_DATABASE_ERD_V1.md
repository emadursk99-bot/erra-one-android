# ERRA ONE — Logical Database ERD v1.0

Status: Design baseline. Physical migrations and application integration remain pending.

## Design rules
- Every business-owned record carries business_id.
- IDs are UUIDs generated on device so offline records can be synchronized.
- Timestamps are UTC ISO-8601; user-facing dates use the device/business locale.
- Posted financial documents are immutable; corrections use linked reversals.
- SQLite is the offline store; PostgreSQL is the cloud authority after sync.
- Never use a shared product/stock row across businesses.

## Main entity groups

### Identity and access
- businesses 1—N business_memberships
- users 1—N business_memberships
- roles N—N permissions through role_permissions
- business_memberships N—1 role (custom permission overrides may be added)
- approval_requests N—1 business; created_by and resolved_by reference users

### Catalogue and inventory
- businesses 1—N products
- products 1—N purchase_lines
- purchase_lines 1—N stock_batches
- products 1—N stock_movements
- stock_batches 1—N stock_allocations
- stock_transfers 1—N stock_transfer_lines
- stock_transfers 1—N transfer_events
- source and destination business IDs are distinct
- destination stock is not available until receipt confirmation

### Sales and customer balances
- businesses 1—N customers
- sales 1—N sale_lines
- sale_lines N—1 products
- sale_lines N—N stock_batches through stock_allocations
- sales 1—N payments
- customer advances are liability/balance records, not revenue
- sales 1—N invoice_tax_lines (tax snapshot)

### Accounting
- businesses 1—N accounts
- journal_entries 1—N journal_lines
- journal_lines N—1 accounts
- posted sales, purchases, payments, expenses, refunds and settlements create journal entries
- every journal entry must balance per business and currency

### ERRA MOTOR
- customers 1—N vehicles
- vehicles 1—N job_cards
- job_cards 1—N job_card_parts
- job_cards 1—N job_card_labour_lines
- warranty_claims N—1 job_cards (optional)

### ERRA SHOPPING
- marketplace_orders 1—N marketplace_order_lines
- marketplace_orders 1—N marketplace_events
- settlements 1—N settlement_lines
- return/refund records link to original order lines and accounting events

### Resilience
- audit_events record actor, business, entity, action and metadata
- sync_outbox stores durable local mutations
- sync_inbox stores processed remote operation IDs for idempotency
- backup_manifests record schema version, checksum, time and backup location metadata

## Key constraints
1. Business IDs must be checked on every relationship and every query.
2. Unique constraints are scoped by business (e.g. business_id + SKU).
3. Stock quantity cannot become negative unless an explicit policy and Owner approval permit it; default is disallow.
4. FIFO allocations must point to received, available stock batches.
5. Transfer destination quantity is zero/ unavailable until receipt is confirmed.
6. Journal entries must balance before posting.
7. A posted document cannot be silently edited or deleted.
8. Sync retries must be idempotent.
