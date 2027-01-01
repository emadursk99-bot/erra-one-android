# ERRA ONE — Implementation Roadmap v1.0

This roadmap is a delivery sequence, not a claim that the listed features already exist.

## Phase 0 — Foundation
- Establish a clean Flutter project and application ID com.erraone.app.
- Add localization (Bengali default, Hindi, English), design tokens, navigation and environment separation.
- Keep the legacy app and database untouched.
- Add CI checks for formatting, static analysis and tests.

## Phase 1 — Data and access foundation
- Define versioned SQLite schema and migration framework.
- Define cloud PostgreSQL schema and server authorization.
- Implement business/workspace isolation, users, roles, permissions and Owner approvals.
- Define audit event model and device identity.

## Phase 2 — Inventory and purchasing
- Products, categories, units, suppliers and purchase documents.
- FIFO stock batches and cost layers.
- Stock adjustments, monthly stock audit and aging.
- Owner-approved inter-business transfer with receipt confirmation and discrepancy workflow.

## Phase 3 — Sales and customer balances
- Sales/invoices, optional invoice-level GST, payments, receivables and customer advances.
- Customer credit limits, payment promises and purchase history.
- PDF/print and barcode billing.
- Reversal/correction workflow for posted documents.

## Phase 4 — Accounting and reporting
- Double-entry journal posting.
- General ledger, trial balance, P&L, balance sheet and cash flow.
- Product-wise gross profit and low-margin alerts.
- Capital, loans, equipment, employee accounting and month close.

## Phase 5 — ERRA MOTOR
- Vehicle records, service intake, job cards, technician assignment.
- Labour/parts consumption and warranty claims.
- Job-card billing integrated with inventory and accounting.

## Phase 6 — ERRA SHOPPING
- Marketplace catalogue and order records.
- Shipping, cancellations, returns and refunds.
- Marketplace fees, settlements and net-profit reconciliation.

## Phase 7 — Offline sync and resilience
- Durable local outbox and idempotent sync API.
- Conflict detection and review workflow.
- Encrypted local/cloud backups and manual export.
- Restore drills, schema compatibility and integrity validation.

## Phase 8 — Release and QA
- Unit, integration, authorization, accounting and sync tests.
- Physical Android testing, including airplane-mode scenarios.
- Verify package ID, signing certificate, versioning and update path.
- Produce signed release APK/AAB only after release gates pass.

## Release gates
- No cross-business data leakage.
- Permission matrix tested for all roles.
- FIFO and stock transfer invariants tested.
- Customer advance and GST accounting reconciled.
- Journal entries reconcile to reports.
- Offline transactions sync without duplication or loss.
- Backup restore passes integrity checks.
- Legacy app remains intact.
- Physical device QA passes.
