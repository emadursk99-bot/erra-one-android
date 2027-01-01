import 'package:flutter/material.dart';
import '../../core/database/app_database.dart';
import '../../core/repositories/purchase_repository.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key, required this.businessId});
  final String businessId;
  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _repo = PurchaseRepository();
  bool _loading = true;
  List<Map<String, Object?>> _history = [];
  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final rows = await _repo.purchaseHistory(widget.businessId);
    if (!mounted) return;
    setState(() { _history = rows; _loading = false; });
  }

  Future<void> _newPurchase() async {
    final db = await AppDatabase.instance.database;
    final suppliers = await db.query('suppliers', where: 'business_id = ? AND active = 1', whereArgs: [widget.businessId], orderBy: 'name');
    final products = await db.query('products', where: 'business_id = ? AND active = 1', whereArgs: [widget.businessId], orderBy: 'name');
    if (!mounted) return;
    if (suppliers.isEmpty || products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('আগে অন্তত একটি সাপ্লায়ার ও পণ্য যোগ করুন')));
      return;
    }
    String supplierId = suppliers.first['id'] as String;
    String productId = products.first['id'] as String;
    final qty = TextEditingController(text: '1');
    final cost = TextEditingController();
    final invoice = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (context) => StatefulBuilder(builder: (context, refresh) => AlertDialog(
      title: const Text('নতুন ক্রয় এন্ট্রি'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<String>(
          initialValue: supplierId,
          decoration: const InputDecoration(labelText: 'সাপ্লায়ার'),
          items: suppliers.map((s) => DropdownMenuItem(value: s['id'] as String, child: Text(s['name'] as String))).toList(),
          onChanged: (v) { if (v != null) refresh(() => supplierId = v); },
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: productId,
          decoration: const InputDecoration(labelText: 'পণ্য'),
          items: products.map((p) => DropdownMenuItem(value: p['id'] as String, child: Text(p['name'] as String))).toList(),
          onChanged: (v) { if (v != null) refresh(() => productId = v); },
        ),
        TextField(controller: qty, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'পরিমাণ (যেমন 2 বা 1.5)')),
        TextField(controller: cost, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'প্রতি ইউনিট ক্রয়মূল্য (₹)')),
        TextField(controller: invoice, decoration: const InputDecoration(labelText: 'ইনভয়েস নম্বর (ঐচ্ছিক)')),
        const SizedBox(height: 8),
        const Text('সংরক্ষণ করলে ক্রয়টি Received হবে এবং FIFO stock batch তৈরি হবে।', style: TextStyle(fontSize: 12)),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('বাতিল')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('সংরক্ষণ')),
      ],
    )));
    if (ok != true) return;
    try {
      final q = double.parse(qty.text.trim());
      final price = double.parse(cost.text.trim());
      if (!q.isFinite || !price.isFinite || q <= 0 || price < 0 || q * 1000 > 9000000000000 || price * 100 > 9000000000000) {
        throw const FormatException('পরিমাণ বা মূল্য সঠিক নয়');
      }
      await _repo.receivePurchase(
        businessId: widget.businessId,
        supplierId: supplierId,
        invoiceNumber: invoice.text,
        lines: [PurchaseLineInput(productId: productId, quantityMilli: (q * 1000).round(), unitCostPaise: (price * 100).round())],
      );
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ক্রয় সংরক্ষণ হয়েছে, স্টক যোগ হয়েছে')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('সংরক্ষণ হয়নি: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ক্রয় ও স্টক')),
    floatingActionButton: FloatingActionButton.extended(onPressed: _newPurchase, icon: const Icon(Icons.add), label: const Text('নতুন ক্রয়')),
    body: _loading ? const Center(child: CircularProgressIndicator()) : _history.isEmpty
      ? const Center(child: Text('এখনো কোনো ক্রয় এন্ট্রি নেই'))
      : RefreshIndicator(onRefresh: _load, child: ListView.separated(
          padding: const EdgeInsets.all(12), itemCount: _history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (context, i) {
            final row = _history[i];
            final amount = ((row['total_amount_paise'] as int) / 100).toStringAsFixed(2);
            return Card(child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.shopping_bag_outlined)),
              title: Text(row['supplier_name'] as String),
              subtitle: Text('ইনভয়েস: ${row['invoice_number'] ?? 'নেই'}\n${row['purchased_at']}'),
              isThreeLine: true,
              trailing: Text('₹$amount', style: const TextStyle(fontWeight: FontWeight.bold)),
            ));
          },
        )),
  );
}
