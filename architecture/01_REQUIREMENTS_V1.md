# ERRA ONE — Requirements Baseline v1.0

Status: Approved architecture baseline; implementation not yet complete.
Date: 2027-01-01

## 1. Product identity
- App name: ERRA ONE
- Android application ID: com.erraone.app
- Default language: Bengali; Hindi and English supported.
- Currency: INR (₹).
- Workspaces: ERRA MOTOR and ERRA SHOPPING.
- This is a new application architecture with a new database. Do not migrate or overwrite legacy application data.

## 2. Core principles
1. Offline-first: core business operations must work without internet.
2. Cloud synchronization resumes safely when connectivity returns.
3. Strict tenant/workspace isolation between ERRA MOTOR and ERRA SHOPPING.
4. Role-based access: Owner, Manager, Employee; Owner assigns users to businesses and permissions.
5. Financial and inventory changes must be auditable.
6. No destructive update of the legacy app or its data during development.

## 3. Confirmed business rules
- Each business maintains separate products, stock, customers/suppliers as configured, sales and accounts.
- Inter-business stock transfer requires Owner approval.
- Source stock is reserved after approval; destination stock becomes available only after destination receipt is checked and confirmed.
- Transfer lifecycle: Draft → Owner Approval → Source Stock Reserved → Dispatched → In Transit → Destination Check → Receive Confirmed → Destination Stock Available.
- Quantity/condition mismatch enters discrepancy review; do not silently adjust.
- Inventory costing uses FIFO.
- Customer payment exceeding the amount due is recorded as Customer Advance, not discarded or silently treated as income.
- GST is optional and configured at invoice/item level. Multiple tax rates may exist on one invoice. Tax details are snapshotted on the posted invoice.
- GST calculation must support applicable CGST/SGST or IGST treatment; tax-inclusive/exclusive price mode must be explicit.
- Posted financial documents are corrected through reversal/correction entries, not destructive edits.
- Backup: automatic local, encrypted cloud when online, and manual export. Restore must validate integrity and schema version.

## 4. Functional scope
### Shared
- Owner/Manager/Employee access and permission assignment
- Customer and supplier records
- Products, categories, units, purchase, sales, payments and expenses
- FIFO inventory batches, stock adjustments and stock audit
- Purchase orders and quotations
- Customer credit limits, payment promises and customer advances
- Supplier price comparison and supplier ledger export
- Barcode billing, customer loyalty and document printing/export
- Audit log, low-profit alert, stock aging and discrepancy detection
- Equipment, employee, capital and loan accounting
- Daily/monthly targets and monthly account closing
- Financial position, product-wise profit, cash flow, P&L and balance sheet reports

### ERRA MOTOR
- Vehicle/customer intake
- Service job cards
- Technician assignment, labour and parts usage
- Warranty claim tracking

### ERRA SHOPPING
- Marketplace product catalogue
- Orders, shipping, cancellations and returns
- Marketplace fees, settlements and net-profit reconciliation

## 5. Accounting requirements
- Use double-entry accounting as the source of truth for posted financial events.
- Maintain separate ledgers per business.
- Distinguish sales revenue, tax payable, customer advances, receivables, inventory, COGS, expenses and settlement balances.
- FIFO cost layers must be traceable to purchase receipts.
- Do not count customer advances as revenue until earned through a valid sale/service event.
- Reports must reconcile to posted journal entries.

## 6. Offline and sync requirements
- Local database is authoritative for immediate offline user interaction.
- Every mutation has stable ID, business ID, device ID, local sequence, timestamp and sync state.
- Use idempotent server operations and conflict detection.
- Financial postings must never be merged by last-write-wins.
- Conflicts involving stock, payments, invoices or approvals require deterministic validation and, where needed, Owner review.
- Keep an immutable audit trail for accepted and rejected sync operations.

## 7. Security
- Enforce business isolation in application and server authorization layers.
- Least-privilege permissions; Manager and Employee do not receive Owner powers by default.
- Owner approval for configured sensitive actions.
- Store secrets outside source control. Never commit signing keys, passwords, tokens or production credentials.
- Encrypt backups and protect restore operations.
- Require re-authentication for high-risk operations.

## 8. Release safety
- Do not uninstall, overwrite or clear the legacy app.
- Before distributing an update, verify application ID and signing certificate compatibility.
- The approved application ID is com.erraone.app, but compatibility with any legacy installed package/signing key is not yet verified.
- A release is not complete until automated tests, restore tests and physical Android device QA pass.
- A debug APK is not a production release.

## 9. Definition of done
A feature is complete only when its UI, persistence, authorization, accounting/inventory effects, offline behavior, sync behavior, audit trail and automated tests are implemented and verified.
