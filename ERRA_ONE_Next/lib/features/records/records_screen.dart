import 'package:flutter/material.dart';
import '../../core/repositories/business_repository.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, required this.businessId, required this.businessName});
  final String businessId;
  final String businessName;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final _repository = BusinessRepository();
  String _section = 'products';
  bool _loading = true;
  List<Map<String, Object?>> _rows = const [];

  String get _title => switch (_section) {
    'products' => 'পণ্য ও স্টক',
    'customers' => 'কাস্টমার',
    _ => 'সাপ্লায়ার',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await _repository.list(_section, widget.businessId);
    if (!mounted) return;
    setState(() { _rows = rows; _loading = false; });
  }

  Future<void> _add() async {
    final name = TextEditingController();
    final detail = TextEditingController();
    final isProduct = _section == 'products';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isProduct ? 'নতুন পণ্য' : _section == 'customers' ? 'নতুন কাস্টমার' : 'নতুন সাপ্লায়ার'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, autofocus: true, decoration: InputDecoration(labelText: isProduct ? 'পণ্যের নাম *' : 'নাম *')),
          const SizedBox(height: 10),
          TextField(controller: detail, keyboardType: isProduct ? TextInputType.text : TextInputType.phone,
            decoration: InputDecoration(labelText: isProduct ? 'SKU / কোড (ঐচ্ছিক)' : 'মোবাইল নম্বর (ঐচ্ছিক)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('বাতিল')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('সংরক্ষণ')),
        ],
      ),
    );
    if (saved != true) return;
    try {
      if (isProduct) {
        await _repository.addProduct(businessId: widget.businessId, name: name.text, sku: detail.text);
      } else {
        await _repository.addParty(table: _section, businessId: widget.businessId, name: name.text, phone: detail.text);
      }
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('তথ্য সংরক্ষণ হয়েছে')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('সংরক্ষণ হয়নি: $e')));
    }
  }

  Future<void> _deactivate(Map<String, Object?> row) async {
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('নিষ্ক্রিয় করবেন?'),
      content: Text('${row['name']} তালিকা থেকে লুকানো হবে।'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('না')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('হ্যাঁ, নিষ্ক্রিয়')),
      ],
    ));
    if (ok == true) {
      await _repository.deactivate(table: _section, id: row['id'] as String, businessId: widget.businessId);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_title)),
    floatingActionButton: FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('নতুন যোগ করুন')),
    body: Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'products', label: Text('পণ্য'), icon: Icon(Icons.inventory_2_outlined)),
          ButtonSegment(value: 'customers', label: Text('কাস্টমার'), icon: Icon(Icons.people_outline)),
          ButtonSegment(value: 'suppliers', label: Text('সাপ্লায়ার'), icon: Icon(Icons.local_shipping_outlined)),
        ],
        selected: {_section},
        onSelectionChanged: (value) { setState(() => _section = value.first); _load(); },
      )),
      Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) :
        _rows.isEmpty ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
          const SizedBox(height: 8), Text('এখনো কোনো $_title যোগ করা হয়নি'),
          const SizedBox(height: 8), const Text('নতুন যোগ করুন চাপ দিয়ে শুরু করুন'),
        ])) : RefreshIndicator(onRefresh: _load, child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
          itemCount: _rows.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (context, index) {
            final row = _rows[index];
            return Card(child: ListTile(
              leading: CircleAvatar(child: Icon(_section == 'products' ? Icons.inventory_2_outlined : Icons.person_outline)),
              title: Text(row['name'] as String),
              subtitle: Text(_section == 'products'
                ? 'SKU: ${row['sku'] ?? 'নেই'}  •  একক: ${row['unit_code']}'
                : 'মোবাইল: ${row['phone'] ?? 'নেই'}'),
              trailing: IconButton(tooltip: 'নিষ্ক্রিয় করুন', icon: const Icon(Icons.archive_outlined), onPressed: () => _deactivate(row)),
            ));
          },
        )),
      ),
    ]),
  );
}
