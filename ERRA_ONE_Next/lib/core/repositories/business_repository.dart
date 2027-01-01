import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class BusinessRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<List<Map<String, Object?>>> list(String table, String businessId) async {
    if (!const {'products', 'customers', 'suppliers'}.contains(table)) {
      throw ArgumentError.value(table, 'table', 'Unsupported business table');
    }
    final db = await _db;
    return db.query(table,
        where: 'business_id = ? AND active = 1',
        whereArgs: [businessId],
        orderBy: 'name COLLATE NOCASE');
  }

  Future<void> addProduct({
    required String businessId,
    required String name,
    String? sku,
    String unitCode = 'PCS',
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('পণ্যের নাম লিখুন');
    final db = await _db;
    await db.insert('products', {
      'id': _id('prd'),
      'business_id': businessId,
      'sku': sku?.trim().isEmpty == true ? null : sku?.trim(),
      'name': cleanName,
      'unit_code': unitCode,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> addParty({
    required String table,
    required String businessId,
    required String name,
    String? phone,
  }) async {
    if (table != 'customers' && table != 'suppliers') {
      throw ArgumentError.value(table, 'table');
    }
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('নাম লিখুন');
    final db = await _db;
    await db.insert(table, {
      'id': _id(table == 'customers' ? 'cus' : 'sup'),
      'business_id': businessId,
      'name': cleanName,
      'phone': phone?.trim().isEmpty == true ? null : phone?.trim(),
    });
  }

  Future<void> deactivate({
    required String table,
    required String id,
    required String businessId,
  }) async {
    if (!const {'products', 'customers', 'suppliers'}.contains(table)) {
      throw ArgumentError.value(table, 'table');
    }
    final db = await _db;
    await db.update(table, {'active': 0},
        where: 'id = ? AND business_id = ?', whereArgs: [id, businessId]);
  }

  String _id(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
}
