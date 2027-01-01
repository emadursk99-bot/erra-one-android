-- ERRA ONE PostgreSQL cloud schema foundation v1.0
-- Design baseline; validate and adapt alongside SQLite migrations before production.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE businesses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  currency_code char(3) NOT NULL DEFAULT 'INR',
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE app_users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_subject text NOT NULL UNIQUE,
  display_name text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (code IN ('OWNER','MANAGER','EMPLOYEE')),
  name text NOT NULL
);

CREATE TABLE permissions (
  code text PRIMARY KEY,
  description text NOT NULL,
  owner_only boolean NOT NULL DEFAULT false
);

CREATE TABLE role_permissions (
  role_id uuid NOT NULL REFERENCES roles(id),
  permission_code text NOT NULL REFERENCES permissions(code),
  PRIMARY KEY (role_id, permission_code)
);

CREATE TABLE business_memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  user_id uuid NOT NULL REFERENCES app_users(id),
  role_id uuid NOT NULL REFERENCES roles(id),
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, user_id)
);

CREATE TABLE membership_permission_overrides (
  membership_id uuid NOT NULL REFERENCES business_memberships(id),
  permission_code text NOT NULL REFERENCES permissions(code),
  allowed boolean NOT NULL,
  PRIMARY KEY (membership_id, permission_code)
);

CREATE TABLE customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  name text NOT NULL,
  phone text,
  email text,
  credit_limit numeric(18,2) NOT NULL DEFAULT 0 CHECK (credit_limit >= 0),
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, id)
);

CREATE TABLE suppliers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  name text NOT NULL,
  phone text,
  tax_id text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, id)
);

CREATE TABLE products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  sku text,
  name text NOT NULL,
  category text,
  unit_code text NOT NULL DEFAULT 'PCS',
  barcode text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, id),
  UNIQUE (business_id, sku)
);
CREATE UNIQUE INDEX products_business_barcode_uq ON products(business_id, barcode) WHERE barcode IS NOT NULL;

CREATE TABLE purchase_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  supplier_id uuid NOT NULL,
  document_no text NOT NULL,
  document_date date NOT NULL,
  status text NOT NULL CHECK (status IN ('DRAFT','POSTED','REVERSED')),
  subtotal numeric(18,2) NOT NULL DEFAULT 0,
  tax_total numeric(18,2) NOT NULL DEFAULT 0,
  grand_total numeric(18,2) NOT NULL DEFAULT 0,
  created_by uuid NOT NULL REFERENCES app_users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, id),
  UNIQUE (business_id, document_no),
  FOREIGN KEY (business_id, supplier_id) REFERENCES suppliers(business_id, id)
);

CREATE TABLE purchase_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL,
  purchase_id uuid NOT NULL,
  product_id uuid NOT NULL,
  quantity numeric(18,3) NOT NULL CHECK (quantity > 0),
  unit_cost numeric(18,4) NOT NULL CHECK (unit_cost >= 0),
  tax_rate numeric(7,4) NOT NULL DEFAULT 0 CHECK (tax_rate >= 0),
  line_total numeric(18,2) NOT NULL CHECK (line_total >= 0),
  FOREIGN KEY (business_id, purchase_id) REFERENCES purchase_documents(business_id, id),
  FOREIGN KEY (business_id, product_id) REFERENCES products(business_id, id)
);

CREATE TABLE stock_batches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL,
  product_id uuid NOT NULL,
  purchase_line_id uuid REFERENCES purchase_lines(id),
  received_at timestamptz NOT NULL,
  original_qty numeric(18,3) NOT NULL CHECK (original_qty >= 0),
  remaining_qty numeric(18,3) NOT NULL CHECK (remaining_qty >= 0 AND remaining_qty <= original_qty),
  unit_cost numeric(18,4) NOT NULL CHECK (unit_cost >= 0),
  state text NOT NULL DEFAULT 'AVAILABLE' CHECK (state IN ('AVAILABLE','RESERVED','DEPLETED','QUARANTINED')),
  FOREIGN KEY (business_id, product_id) REFERENCES products(business_id, id)
);

CREATE TABLE stock_movements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  product_id uuid NOT NULL,
  movement_type text NOT NULL,
  quantity_delta numeric(18,3) NOT NULL CHECK (quantity_delta <> 0),
  reference_type text NOT NULL,
  reference_id uuid NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  actor_user_id uuid NOT NULL REFERENCES app_users(id),
  FOREIGN KEY (business_id, product_id) REFERENCES products(business_id, id)
);

CREATE TABLE stock_transfers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_business_id uuid NOT NULL REFERENCES businesses(id),
  destination_business_id uuid NOT NULL REFERENCES businesses(id),
  status text NOT NULL CHECK (status IN ('DRAFT','PENDING_APPROVAL','APPROVED','RESERVED','DISPATCHED','IN_TRANSIT','DESTINATION_CHECK','RECEIVED','DISCREPANCY_REVIEW','REJECTED','CANCELLED')),
  requested_by uuid NOT NULL REFERENCES app_users(id),
  approved_by uuid REFERENCES app_users(id),
  dispatched_at timestamptz,
  received_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (source_business_id <> destination_business_id)
);

CREATE TABLE stock_transfer_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transfer_id uuid NOT NULL REFERENCES stock_transfers(id),
  product_id uuid NOT NULL,
  requested_qty numeric(18,3) NOT NULL CHECK (requested_qty > 0),
  dispatched_qty numeric(18,3) NOT NULL DEFAULT 0 CHECK (dispatched_qty >= 0),
  accepted_qty numeric(18,3) CHECK (accepted_qty IS NULL OR accepted_qty >= 0)
);

CREATE TABLE transfer_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  transfer_id uuid NOT NULL REFERENCES stock_transfers(id),
  event_type text NOT NULL,
  actor_user_id uuid NOT NULL REFERENCES app_users(id),
  notes text,
  occurred_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE sales (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  customer_id uuid,
  invoice_no text NOT NULL,
  invoice_date date NOT NULL,
  status text NOT NULL CHECK (status IN ('DRAFT','POSTED','REVERSED')),
  subtotal numeric(18,2) NOT NULL DEFAULT 0,
  tax_total numeric(18,2) NOT NULL DEFAULT 0,
  grand_total numeric(18,2) NOT NULL DEFAULT 0,
  created_by uuid NOT NULL REFERENCES app_users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, id),
  UNIQUE (business_id, invoice_no),
  FOREIGN KEY (business_id, customer_id) REFERENCES customers(business_id, id)
);

CREATE TABLE sale_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL,
  sale_id uuid NOT NULL,
  product_id uuid NOT NULL,
  quantity numeric(18,3) NOT NULL CHECK (quantity > 0),
  unit_price numeric(18,2) NOT NULL CHECK (unit_price >= 0),
  line_total numeric(18,2) NOT NULL CHECK (line_total >= 0),
  FOREIGN KEY (business_id, sale_id) REFERENCES sales(business_id, id),
  FOREIGN KEY (business_id, product_id) REFERENCES products(business_id, id)
);

CREATE TABLE stock_allocations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL,
  stock_batch_id uuid NOT NULL REFERENCES stock_batches(id),
  sale_line_id uuid REFERENCES sale_lines(id),
  quantity numeric(18,3) NOT NULL CHECK (quantity > 0),
  unit_cost numeric(18,4) NOT NULL CHECK (unit_cost >= 0),
  allocated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE invoice_tax_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  sale_id uuid NOT NULL REFERENCES sales(id),
  sale_line_id uuid REFERENCES sale_lines(id),
  tax_kind text NOT NULL CHECK (tax_kind IN ('CGST','SGST','IGST','CESS','OTHER','NONE')),
  rate numeric(7,4) NOT NULL CHECK (rate >= 0),
  taxable_value numeric(18,2) NOT NULL CHECK (taxable_value >= 0),
  tax_amount numeric(18,2) NOT NULL CHECK (tax_amount >= 0),
  price_mode text NOT NULL CHECK (price_mode IN ('INCLUSIVE','EXCLUSIVE','NOT_APPLICABLE'))
);

CREATE TABLE payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  customer_id uuid,
  sale_id uuid,
  amount numeric(18,2) NOT NULL CHECK (amount > 0),
  method text NOT NULL,
  reference text,
  received_at timestamptz NOT NULL DEFAULT now(),
  received_by uuid NOT NULL REFERENCES app_users(id),
  FOREIGN KEY (business_id, customer_id) REFERENCES customers(business_id, id),
  FOREIGN KEY (business_id, sale_id) REFERENCES sales(business_id, id)
);

CREATE TABLE customer_advances (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  customer_id uuid NOT NULL,
  payment_id uuid NOT NULL REFERENCES payments(id),
  original_amount numeric(18,2) NOT NULL CHECK (original_amount > 0),
  unapplied_amount numeric(18,2) NOT NULL CHECK (unapplied_amount >= 0 AND unapplied_amount <= original_amount),
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (business_id, customer_id) REFERENCES customers(business_id, id)
);

CREATE TABLE chart_of_accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  code text NOT NULL,
  name text NOT NULL,
  account_type text NOT NULL CHECK (account_type IN ('ASSET','LIABILITY','EQUITY','INCOME','EXPENSE')),
  active boolean NOT NULL DEFAULT true,
  UNIQUE (business_id, id),
  UNIQUE (business_id, code)
);

CREATE TABLE journal_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  entry_no text NOT NULL,
  entry_date date NOT NULL,
  source_type text NOT NULL,
  source_id uuid,
  status text NOT NULL CHECK (status IN ('DRAFT','POSTED','REVERSED')),
  reversal_of uuid REFERENCES journal_entries(id),
  created_by uuid NOT NULL REFERENCES app_users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (business_id, id),
  UNIQUE (business_id, entry_no)
);

CREATE TABLE journal_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL,
  journal_entry_id uuid NOT NULL,
  account_id uuid NOT NULL,
  debit numeric(18,2) NOT NULL DEFAULT 0 CHECK (debit >= 0),
  credit numeric(18,2) NOT NULL DEFAULT 0 CHECK (credit >= 0),
  memo text,
  CHECK ((debit > 0 AND credit = 0) OR (credit > 0 AND debit = 0)),
  FOREIGN KEY (business_id, journal_entry_id) REFERENCES journal_entries(business_id, id),
  FOREIGN KEY (business_id, account_id) REFERENCES chart_of_accounts(business_id, id)
);

CREATE TABLE approval_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid NOT NULL REFERENCES businesses(id),
  action_code text NOT NULL,
  payload_hash text NOT NULL,
  requested_by uuid NOT NULL REFERENCES app_users(id),
  resolved_by uuid REFERENCES app_users(id),
  status text NOT NULL CHECK (status IN ('PENDING','APPROVED','REJECTED','EXPIRED','CANCELLED')),
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz
);

CREATE TABLE audit_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid REFERENCES businesses(id),
  actor_user_id uuid REFERENCES app_users(id),
  device_id text,
  action_code text NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid,
  result text NOT NULL,
  reason text,
  correlation_id uuid,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  occurred_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE sync_operations (
  operation_id uuid PRIMARY KEY,
  business_id uuid NOT NULL REFERENCES businesses(id),
  device_id text NOT NULL,
  actor_user_id uuid NOT NULL REFERENCES app_users(id),
  entity_type text NOT NULL,
  entity_id uuid NOT NULL,
  operation_type text NOT NULL,
  payload jsonb NOT NULL,
  payload_hash text NOT NULL,
  server_result jsonb,
  status text NOT NULL CHECK (status IN ('ACCEPTED','REJECTED','CONFLICT')),
  received_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE backup_manifests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id uuid REFERENCES businesses(id),
  schema_version integer NOT NULL,
  app_version text NOT NULL,
  checksum_sha256 text NOT NULL,
  encrypted boolean NOT NULL DEFAULT true,
  key_version text NOT NULL,
  storage_reference text NOT NULL,
  status text NOT NULL CHECK (status IN ('PENDING','VERIFIED','FAILED')),
  created_at timestamptz NOT NULL DEFAULT now()
);

-- NOTE: Add RLS policies before exposing any table through an API.
-- Journal balance, FIFO consumption, transfer atomicity, and invoice posting
-- must be enforced by transactional server functions, not client-side checks alone.
