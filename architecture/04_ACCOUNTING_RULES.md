# ERRA ONE — Accounting Rules v1.0

## General
- INR is the default currency.
- Each business has a separate chart of accounts and ledger.
- Posted transactions use double-entry journals.
- Journal totals must satisfy total debits = total credits for each posted entry.
- Never delete or overwrite a posted journal. Use a linked reversal and replacement entry.
- Tax collected is a liability, not sales income.
- Customer advances are liabilities until applied to a valid invoice/service.

## Purchase and inventory
On receipt of inventory:
- Debit Inventory (net eligible cost).
- Debit Input GST receivable where legally applicable and eligible.
- Credit Supplier Payable / Cash / Bank as settlement requires.
- Create FIFO stock batches using landed unit cost.
- Freight and other directly attributable costs may be capitalized into inventory only under a documented policy.

## Sale
On invoice posting:
- Debit Cash/Bank/Receivable for gross amount due.
- Credit Sales Revenue for taxable value excluding tax.
- Credit applicable output tax liability accounts.
- On inventory issue, debit Cost of Goods Sold and credit Inventory using FIFO allocations.
- Record sale and inventory posting atomically.

## Customer payment and advance
- Payment against an invoice reduces receivable.
- Amount received above open receivable is posted to Customer Advances (liability).
- Applying advance to a later invoice debits Customer Advances and credits Receivable.
- Do not count an advance as revenue on receipt.

## GST
- GST is optional; no tax means an explicit zero-tax invoice state.
- Store tax rate, tax type, taxable value, tax amount and inclusive/exclusive mode as an immutable invoice snapshot.
- Support applicable CGST + SGST or IGST based on validated place-of-supply rules.
- Tax rate selection must be configured and reviewed by the business; do not infer statutory treatment from a product name.
- Tax reports reconcile to output/input tax ledger balances.

## Refunds and returns
- Link refund to original sale/invoice and original payment where possible.
- Reverse revenue, output tax and COGS/inventory according to returned condition and applicable accounting policy.
- Damaged or non-resalable returns go to quarantine/expense workflow, not available stock.
- Marketplace refunds must reconcile with settlement deductions.

## Expenses and assets
- Ordinary expenses debit the relevant expense account and credit cash/bank/payable.
- Equipment meeting capitalization policy is recorded as an asset; depreciation policy is separately configured.
- Loan principal is liability reduction; interest is expense. Do not classify loan principal as expense.

## Marketplace settlement
- Record gross order value, marketplace fees, tax withheld/collected where applicable, refunds, reserves and net settlement separately.
- Reconcile payout to bank receipt; never treat net payout as gross revenue.

## Month close
- Reconcile cash, bank, receivables, payables, inventory, advances, GST and marketplace settlements.
- Produce trial balance and financial statements.
- Lock closed periods; corrections after close require authorized adjustment entries and audit reason.
