from pathlib import Path

root = Path("ERRA_ONE_Android/lib")

sales = root / "features/sales/sales_screen.dart"
s = sales.read_text(encoding="utf-8")
s = s.replace(
    "final _discount = TextEditingController(text: '0'), _tax = TextEditingController(text: '0'), _paid = TextEditingController(text: '0'), _note = TextEditingController();",
    "final _discount = TextEditingController(text: '0'), _tax = TextEditingController(), _paid = TextEditingController(text: '0'), _note = TextEditingController();"
)
s = s.replace("labelText: 'Tax ₹'", "labelText: 'Tax (ঐচ্ছিক) ₹', helperText: 'Tax না থাকলে ফাঁকা রাখুন'")
s = s.replace(
    "if (discount < 0 || tax < 0 || paid < 0 || discount > _subtotal || paid > _total) { _toast('ডিসকাউন্ট, ট্যাক্স বা পেমেন্টের পরিমাণ যাচাই করুন।'); return; }",
    "if (discount < 0 || tax < 0 || paid < 0 || discount > _subtotal) { _toast('ডিসকাউন্ট, ট্যাক্স বা পেমেন্টের পরিমাণ সঠিক নয়।'); return; }\\n    if (paid > _total) { _toast('পরিশোধের টাকা মোট বিলের চেয়ে বেশি। আদায়ের অঙ্ক ঠিক করুন।'); return; }"
)
sales.write_text(s, encoding="utf-8")

screen = root / "features/purchases/purchase_stock_screen.dart"
s = screen.read_text(encoding="utf-8")
s = s.replace(
    "return Card(child: ListTile(leading: CircleAvatar(backgroundColor: low ? Colors.orange.withValues(alpha: .12) : Colors.teal.withValues(alpha: .12)",
    "return Card(child: ListTile(onTap: () => _showProductDetails(p), leading: CircleAvatar(backgroundColor: low ? Colors.orange.withValues(alpha: .12) : Colors.teal.withValues(alpha: .12)"
)
method = r'''
  Future<void> _showProductDetails(Map<String, Object?> product) async {
    if (_businessId == null) return;
    final db = await ErraDatabase.instance.database;
    final id = product['id'].toString();
    final rows = await db.rawQuery(
      'SELECT p.*, COALESCE(SUM(b.quantity_remaining), 0) AS stock_qty, COALESCE(SUM(b.quantity_remaining * b.unit_cost_paise), 0) AS stock_value_paise FROM products p LEFT JOIN stock_batches b ON b.product_id=p.id AND b.business_id=p.business_id WHERE p.business_id=? AND p.id=? GROUP BY p.id LIMIT 1',
      [_businessId, id],
    );
    if (rows.isEmpty || !mounted) return;
    final d = rows.first;
    final batches = await db.rawQuery(
      'SELECT b.*, s.name AS supplier_name FROM stock_batches b LEFT JOIN suppliers s ON s.id=b.supplier_id WHERE b.business_id=? AND b.product_id=? ORDER BY b.received_at DESC',
      [_businessId, id],
    );
    final moves = await db.query('stock_movements', where: 'business_id = ? AND product_id = ?', whereArgs: [_businessId, id], orderBy: 'occurred_at DESC', limit: 100);
    if (!mounted) return;
    String money(Object? v) => _money.format(((v as num?) ?? 0) / 100);
    String date(Object? v) {
      final dt = DateTime.tryParse(v?.toString() ?? '');
      return dt == null ? 'তারিখ নেই' : DateFormat('dd-MM-yyyy, hh:mm a').format(dt.toLocal());
    }
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true, showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false, initialChildSize: .84, minChildSize: .5, maxChildSize: .96,
        builder: (context, controller) => ListView(
          controller: controller, padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          children: [
            Text(d['name'].toString(), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(children: [
              _detailRow('SKU / পণ্য কোড', d['sku']?.toString() ?? 'নেই'),
              _detailRow('বারকোড', d['barcode']?.toString() ?? 'নেই'),
              _detailRow('ক্যাটাগরি', d['category']?.toString() ?? 'নেই'),
              _detailRow('একক', d['unit']?.toString() ?? 'pcs'),
              _detailRow('ক্রয়মূল্য', money(d['purchase_price_paise'])),
              _detailRow('বিক্রয়মূল্য', money(d['sale_price_paise'])),
              _detailRow('বর্তমান স্টক', d['stock_qty'].toString() + ' ' + d['unit'].toString()),
              _detailRow('স্টকের মোট মূল্য', money(d['stock_value_paise'])),
              _detailRow('কম স্টক সতর্কতা', d['min_stock'].toString() + ' ' + d['unit'].toString()),
              _detailRow('অবস্থা', (d['is_active'] as int? ?? 0) == 1 ? 'সক্রিয়' : 'নিষ্ক্রিয়'),
            ]))),
            const SizedBox(height: 14),
            Text('ক্রয় ব্যাচের বিস্তারিত', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            if (batches.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('কোনো ক্রয় ব্যাচ নেই।')),
            ...batches.map((b) => Card(child: ListTile(
              title: Text('ব্যাচ: ' + (b['batch_code']?.toString() ?? 'নম্বর নেই')),
              subtitle: Text('তারিখ: ' + date(b['received_at']) + '\nসাপ্লায়ার: ' + (b['supplier_name']?.toString() ?? 'উল্লেখ নেই') + '\nপ্রাপ্ত: ' + b['quantity_received'].toString() + ' • অবশিষ্ট: ' + b['quantity_remaining'].toString()),
              isThreeLine: true, trailing: Text(money(b['unit_cost_paise']), style: const TextStyle(fontWeight: FontWeight.w800)),
            ))),
            const SizedBox(height: 14),
            Text('স্টক লেনদেনের ইতিহাস', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            if (moves.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('এখনও কোনো স্টক লেনদেন নেই।')),
            ...moves.map((m) {
              final incoming = (m['quantity_in'] as num? ?? 0).toDouble();
              final outgoing = (m['quantity_out'] as num? ?? 0).toDouble();
              return Card(child: ListTile(
                leading: Icon(incoming > 0 ? Icons.add_circle_outline : Icons.remove_circle_outline, color: incoming > 0 ? Colors.green : Colors.deepOrange),
                title: Text(m['movement_type']?.toString() ?? 'স্টক পরিবর্তন'),
                subtitle: Text(date(m['occurred_at']) + '\n' + (m['note']?.toString() ?? '')),
                isThreeLine: true,
                trailing: Text(incoming > 0 ? '+' + incoming.toStringAsFixed(2) : '-' + outgoing.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w900)),
              ));
            }),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: const TextStyle(color: Colors.grey))),
      const SizedBox(width: 10),
      Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
    ]),
  );

'''
if "Future<void> _showProductDetails(" not in s:
    anchor = "  Future<void> _newPurchase() async {"
    if anchor not in s:
        raise SystemExit("Purchase screen insertion point not found.")
    s = s.replace(anchor, method + anchor, 1)
screen.write_text(s, encoding="utf-8")
print("Source fixes applied.")
