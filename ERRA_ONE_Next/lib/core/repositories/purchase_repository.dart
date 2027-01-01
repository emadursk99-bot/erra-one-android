import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class PurchaseLineInput {
  const PurchaseLineInput({
    required this.productId,
    required this.quantityMilli,
    required this.unitCostPaise,
  });
  final String productId;
  final int quantityMilli;
  final int unitCostPaise;
}

class PurchaseRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<String> receivePurchase({
    required String businessId,
    required String supplierId,
    required List<PurchaseLineInput> lines,
    String? invoiceNumber,
    DateTime? purchasedAt,
  }) async {
    if (lines.isEmpty) throw ArgumentError('কমপক্ষে একটি পণ্য যোগ করুন');
    if (lines.any((line) => line.quantityMilli <= 0 || line.unitCostPaise < 0)) {
      throw ArgumentError('পরিমাণ ও ক্রয়মূল্য সঠিক নয়');
    }
    final db = await _db;
    final purchaseId = _id('pur');
    await db.transaction((txn) async {
      final supplier = await txn.query('suppliers',
          columns: ['id'],
          where: 'id = ? AND business_id = ? AND active = 1',
          whereArgs: [supplierId, businessId], limit: 1);
      if (supplier.isEmpty) throw StateError('এই ব্যবসার সক্রিয় সাপ্লায়ার পাওয়া যায়নি');

      var total = 0;
      for (final line in lines) {
        final product = await txn.query('products',
            columns: ['id'],
            where: 'id = ? AND business_id = ? AND active = 1',
            whereArgs: [line.productId, businessId], limit: 1);
        if (product.isEmpty) throw StateError('পণ্যটি এই ব্যবসার নয় অথবা নিষ্ক্রিয়');
        total += (line.quantityMilli * line.unitCostPaise / 1000).round();
      }
      final now = DateTime.now().toUtc().toIso8601String();
      await txn.insert('purchases', {
        'id': purchaseId,
        'business_id': businessId,
        'supplier_id': supplierId,
        'invoice_number': invoiceNumber?.trim().isEmpty == true ? null : invoiceNumber?.trim(),
        'purchased_at': (purchasedAt ?? DateTime.now()).toUtc().toIso8601String(),
        'total_amount_paise': total,
        'status': 'RECEIVED',
        'created_at': now,
      });
      for (final line in lines) {
        final lineTotal = (line.quantityMilli * line.unitCostPaise / 1000).round();
        final lineId = _id('pln');
        await txn.insert('purchase_lines', {
          'id': lineId,
          'purchase_id': purchaseId,
          'business_id': businessId,
          'product_id': line.productId,
          'quantity_milli': line.quantityMilli,
          'unit_cost_paise': line.unitCostPaise,
          'line_total_paise': lineTotal,
        });
        await txn.insert('stock_batches', {
          'id': _id('bat'),
          'business_id': businessId,
          'product_id': line.productId,
          'received_at': (purchasedAt ?? DateTime.now()).toUtc().toIso8601String(),
          'original_qty_milli': line.quantityMilli,
          'remaining_qty_milli': line.quantityMilli,
          'unit_cost_paise': line.unitCostPaise,
          'state': 'AVAILABLE',
        });
      }
    });
    return purchaseId;
  }


  /// Deducts quantity from the oldest available batches first.
  /// Returns the total inventory cost in paise for the consumed quantity.
  Future<int> consumeFifo({
    required String businessId,
    required String productId,
    required int quantityMilli,
  }) async {
    if (quantityMilli <= 0) throw ArgumentError('পরিমাণ শূন্যের বেশি হতে হবে');
    final db = await _db;
    return db.transaction((txn) async {
      final batches = await txn.query(
        'stock_batches',
        where: "business_id = ? AND product_id = ? AND state = 'AVAILABLE' AND remaining_qty_milli > 0",
        whereArgs: [businessId, productId],
        orderBy: 'received_at ASC, rowid ASC',
      );
      final available = batches.fold<int>(
        0, (sum, row) => sum + (row['remaining_qty_milli'] as int));
      if (available < quantityMilli) {
        throw StateError('পর্যাপ্ত স্টক নেই। বর্তমান স্টক: $available milli-unit');
      }
      var remaining = quantityMilli;
      var totalCost = 0;
      for (final batch in batches) {
        if (remaining == 0) break;
        final batchQty = batch['remaining_qty_milli'] as int;
        final take = batchQty < remaining ? batchQty : remaining;
        final unitCost = batch['unit_cost_paise'] as int;
        totalCost += (take * unitCost / 1000).round();
        final after = batchQty - take;
        await txn.update(
          'stock_batches',
          {'remaining_qty_milli': after, 'state': after == 0 ? 'DEPLETED' : 'AVAILABLE'},
          where: 'id = ? AND business_id = ?',
          whereArgs: [batch['id'], businessId],
        );
        remaining -= take;
      }
      return totalCost;
    });
  }

  Future<List<Map<String, Object?>>> purchaseHistory(String businessId) async {
    final db = await _db;
    return db.rawQuery('''
      SELECT p.id, p.invoice_number, p.purchased_at, p.total_amount_paise,
             s.name AS supplier_name
      FROM purchases p
      JOIN suppliers s ON s.id = p.supplier_id
      WHERE p.business_id = ?
      ORDER BY p.purchased_at DESC
    ''', [businessId]);
  }

  Future<List<Map<String, Object?>>> stockSummary(String businessId) async {
    final db = await _db;
    return db.rawQuery('''
      SELECT pr.id AS product_id, pr.name,
             COALESCE(SUM(CASE WHEN b.state = 'AVAILABLE' THEN b.remaining_qty_milli ELSE 0 END), 0) AS quantity_milli
      FROM products pr
      LEFT JOIN stock_batches b ON b.product_id = pr.id AND b.business_id = pr.business_id
      WHERE pr.business_id = ? AND pr.active = 1
      GROUP BY pr.id, pr.name
      ORDER BY pr.name COLLATE NOCASE
    ''', [businessId]);
  }

  String _id(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
}
