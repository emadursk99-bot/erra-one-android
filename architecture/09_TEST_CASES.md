# ERRA ONE — Release Acceptance and Test Cases v1.0

## Identity and isolation
- [ ] App ID is com.erraone.app in release build.
- [ ] ERRA MOTOR user cannot read or mutate ERRA SHOPPING records without explicit membership.
- [ ] Manager and Employee cannot invoke Owner-only actions.
- [ ] Permission revocation is enforced on next online validation and sensitive offline actions are blocked when cached authorization is stale.

## Inventory
- [ ] FIFO uses oldest eligible received batch first.
- [ ] Partial batch consumption updates remaining quantity correctly.
- [ ] Concurrent sales cannot oversell the same stock.
- [ ] Stock adjustment requires reason and permission.
- [ ] Stock aging reflects batch receipt date.
- [ ] Transfer destination stock is unavailable before receipt confirmation.
- [ ] Discrepancy on receipt creates a review case and does not silently post missing quantity.

## Sales and payments
- [ ] Sale posting creates balanced revenue, tax and COGS journals.
- [ ] Customer overpayment becomes customer advance.
- [ ] Advance application reduces advance liability and receivable.
- [ ] Repeated payment sync does not duplicate payment.
- [ ] Posted invoice correction creates reversal/correction trail.
- [ ] Zero-GST invoice is supported.
- [ ] Mixed tax rates and inclusive/exclusive pricing calculate from stored snapshots.

## Accounting
- [ ] Every posted journal balances.
- [ ] Trial balance matches ledger.
- [ ] P&L and balance sheet reconcile to journals.
- [ ] Cash flow classifies operating, investing and financing flows.
- [ ] Marketplace gross sales, fees, refunds and net payout reconcile.

## ERRA MOTOR
- [ ] Job card links vehicle, customer, technician, labour and parts.
- [ ] Parts consumption updates FIFO inventory.
- [ ] Warranty claim status and supporting notes are auditable.

## ERRA SHOPPING
- [ ] Order lifecycle, cancellation, return and refund are linked.
- [ ] Settlement reconciliation detects missing/duplicate payout lines.
- [ ] Net profit includes marketplace fees and returns.

## Offline and backup
- [ ] Create sale and purchase in airplane mode.
- [ ] Reconnect syncs each operation once.
- [ ] Conflicting stock/payment operations are flagged, not last-write-wins.
- [ ] Local backup verifies checksum.
- [ ] Cloud backup is not marked complete before verified storage.
- [ ] Restore rejects corrupt, wrong-key and incompatible-schema backups.
- [ ] Restore staging and post-restore accounting checks pass.

## Release
- [ ] Automated unit and integration tests pass.
- [ ] Static analysis passes.
- [ ] Physical Android tests pass on supported Android versions.
- [ ] Package/signing compatibility is verified before update distribution.
- [ ] Legacy application data remains untouched.
- [ ] Signed release APK/AAB is produced and tested; debug build is not treated as production.
