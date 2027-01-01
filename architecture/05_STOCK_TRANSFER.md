# ERRA ONE — Inter-Business Stock Transfer v1.0

## Purpose
Transfer stock between ERRA MOTOR and ERRA SHOPPING without mixing business ledgers or making destination stock available prematurely.

## State machine
Draft → Pending Approval → Approved → Reserved → Dispatched → In Transit → Destination Check → Received → Destination Stock Available.

Alternative terminal/review states: Rejected, Cancelled, Discrepancy Review.

## Rules
1. Source and destination business must be different and active.
2. Requester must have transfer.create permission in source business.
3. Owner approval is required before reservation.
4. Approval is bound to transfer payload hash and expires.
5. On approval, reserve FIFO source batches in a transaction. Reserved stock is not available for sale.
6. Dispatch confirms actual shipped quantity and records dispatch actor/time.
7. In transit stock is not available in either business as sellable stock.
8. Destination receiver checks product, quantity and condition.
9. Only receipt-confirmed accepted quantity creates destination stock batches.
10. Destination batch cost preserves approved transfer cost basis; transfer does not create revenue.
11. Shortage, excess or damage creates discrepancy review. No automatic write-off.
12. Every transition creates an immutable transfer event and audit event.

## Quantity accounting
- Requested quantity: amount requested by destination.
- Reserved quantity: source FIFO stock held for this transfer.
- Dispatched quantity: quantity physically sent.
- Accepted quantity: quantity destination confirms usable/received.
- Discrepancy quantity: dispatched minus accepted, classified by reason.
- Destination available quantity equals accepted quantity only after confirmation.

## Controls
- Prevent double dispatch and duplicate receipt using idempotency keys.
- Prevent cancellation after dispatch without a controlled return/reconciliation workflow.
- Validate business-scoped product mapping; product IDs must not be assumed identical across businesses.
- Transfer line must retain source product, destination product mapping, source FIFO cost layers and accepted cost basis.
- Require notes/photos where condition discrepancy is reported, subject to privacy and storage policy.

## Audit fields
Record transfer ID, both businesses, requester, approver, dispatch actor, receiver, each timestamp, quantities, batch references, payload hash, discrepancy reason and resolution.
