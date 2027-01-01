# ERRA ONE — Security and RBAC v1.0

## Roles
- Owner: full authority within assigned businesses; manages users, permissions, approvals, accounting close and sensitive configuration.
- Manager: operational access explicitly granted by Owner; no implicit access to Owner-only controls.
- Employee: task-specific access only; no implicit access to financial reports or sensitive settings.

## Permission model
Permissions are action-based and business-scoped. Examples:
- product.view / product.create / product.edit
- purchase.create / purchase.post
- stock.view / stock.adjust / stock.transfer.create / stock.transfer.receive
- sale.create / sale.post / sale.refund
- payment.receive / payment.reverse
- customer.view / customer.credit_override
- report.sales.view / report.finance.view
- job_card.create / job_card.close
- marketplace.order.manage / marketplace.settlement.reconcile
- user.manage / permission.assign / approval.resolve
- backup.create / backup.restore / settings.manage

Default-deny: a user receives no permission unless assigned. Owner-only permissions cannot be delegated by Manager or Employee.

## Authorization checks
- Validate authenticated user, active membership, business scope and permission for every command.
- Never trust business_id, role, price, tax, quantity, or approval state supplied by the client without server-side validation.
- Use database row-level security in cloud PostgreSQL as defense in depth.
- Local device access is protected by app lock and device encryption; local checks are not a substitute for server authorization.

## Owner approval
- Sensitive operations create approval_requests with requester, business, action, canonical payload hash, expiry, state and resolver.
- Approval binds to the exact payload hash; editing the request invalidates approval.
- One-time approval token is short-lived, single-use and bound to user/device/action.
- Suggested high-risk actions: stock transfer, stock adjustment above threshold, credit override, refund above threshold, month close, restore, permission change.
- Approval lifecycle: Pending → Approved/Rejected/Expired/Cancelled.
- Never store plaintext owner PIN or password. Use platform secure authentication and server-verifiable short-lived tokens.

## Audit
Record actor, business, device, action, entity, entity ID, timestamp, result, reason and correlation ID.
Audit events are append-only. Do not log passwords, access tokens, full payment credentials or unnecessary personal data.

## Secrets and release
- No production secrets or signing keys in Git.
- Use CI secret storage and least-privilege credentials.
- Rotate compromised credentials; never paste secrets into chat.
- Production backups must be encrypted and restore access audited.
