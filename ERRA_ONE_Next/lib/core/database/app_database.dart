import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  static const schemaVersion = 3;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    final db = await openDatabase(
      p.join(root, 'erra_one_v1.db'),
      version: schemaVersion,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    _database = db;
    return db;
  }


  Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createPurchaseTables(db);
    if (oldVersion < 3) await _createUsersTable(db);
  }

  Future<void> _createPurchaseTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS purchases (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        supplier_id TEXT NOT NULL,
        invoice_number TEXT,
        purchased_at TEXT NOT NULL,
        total_amount_paise INTEGER NOT NULL CHECK(total_amount_paise >= 0),
        status TEXT NOT NULL DEFAULT 'RECEIVED',
        created_at TEXT NOT NULL,
        FOREIGN KEY(business_id) REFERENCES businesses(id),
        FOREIGN KEY(supplier_id) REFERENCES suppliers(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS purchase_lines (
        id TEXT PRIMARY KEY,
        purchase_id TEXT NOT NULL,
        business_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        quantity_milli INTEGER NOT NULL CHECK(quantity_milli > 0),
        unit_cost_paise INTEGER NOT NULL CHECK(unit_cost_paise >= 0),
        line_total_paise INTEGER NOT NULL CHECK(line_total_paise >= 0),
        FOREIGN KEY(purchase_id) REFERENCES purchases(id),
        FOREIGN KEY(business_id) REFERENCES businesses(id),
        FOREIGN KEY(product_id) REFERENCES products(id)
      )
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_stock_fifo ON stock_batches(business_id, product_id, state, received_at)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_purchase_lines_purchase ON purchase_lines(purchase_id)');
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createSchema(Database db, int version) async {
    await _createUsersTable(db);
    await db.execute('''
      CREATE TABLE businesses (
        id TEXT PRIMARY KEY,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'INR',
        active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE memberships (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        role_code TEXT NOT NULL CHECK(role_code IN ('OWNER','MANAGER','EMPLOYEE')),
        active INTEGER NOT NULL DEFAULT 1,
        UNIQUE(business_id, user_id),
        FOREIGN KEY(business_id) REFERENCES businesses(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        sku TEXT,
        name TEXT NOT NULL,
        unit_code TEXT NOT NULL DEFAULT 'PCS',
        active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        UNIQUE(business_id, sku),
        FOREIGN KEY(business_id) REFERENCES businesses(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        credit_limit_paise INTEGER NOT NULL DEFAULT 0 CHECK(credit_limit_paise >= 0),
        active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY(business_id) REFERENCES businesses(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE suppliers (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY(business_id) REFERENCES businesses(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE stock_batches (
        id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        received_at TEXT NOT NULL,
        original_qty_milli INTEGER NOT NULL CHECK(original_qty_milli >= 0),
        remaining_qty_milli INTEGER NOT NULL CHECK(remaining_qty_milli >= 0),
        unit_cost_paise INTEGER NOT NULL CHECK(unit_cost_paise >= 0),
        state TEXT NOT NULL DEFAULT 'AVAILABLE',
        FOREIGN KEY(business_id) REFERENCES businesses(id),
        FOREIGN KEY(product_id) REFERENCES products(id)
      )
    ''');
    await _createPurchaseTables(db);
    await db.execute('''
      CREATE TABLE audit_events (
        id TEXT PRIMARY KEY,
        business_id TEXT,
        actor_user_id TEXT,
        action_code TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        entity_id TEXT,
        result TEXT NOT NULL,
        occurred_at TEXT NOT NULL,
        metadata_json TEXT NOT NULL DEFAULT '{}'
      )
    ''');
    await db.execute('''
      CREATE TABLE sync_outbox (
        operation_id TEXT PRIMARY KEY,
        business_id TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        operation_type TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        payload_hash TEXT NOT NULL,
        created_at TEXT NOT NULL,
        sync_state TEXT NOT NULL DEFAULT 'PENDING',
        retry_count INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.insert('businesses', {
      'id': 'erra-motor',
      'code': 'ERRA_MOTOR',
      'name': 'ERRA MOTOR',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
    await db.insert('businesses', {
      'id': 'erra-shopping',
      'code': 'ERRA_SHOPPING',
      'name': 'ERRA SHOPPING',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
