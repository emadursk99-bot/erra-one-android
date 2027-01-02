import 'package:flutter/material.dart';
import '../../core/repositories/team_repository.dart';

class TeamSettingsScreen extends StatefulWidget {
  const TeamSettingsScreen({super.key, required this.businessId, required this.businessName});
  final String businessId;
  final String businessName;

  @override
  State<TeamSettingsScreen> createState() => _TeamSettingsScreenState();
}

class _TeamSettingsScreenState extends State<TeamSettingsScreen> {
  final _repo = TeamRepository();
  final _ownerName = TextEditingController();
  final _ownerPhone = TextEditingController();
  final _ownerEmail = TextEditingController();
  List<Map<String, Object?>> _members = [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ownerName.dispose();
    _ownerPhone.dispose();
    _ownerEmail.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final owner = await _repo.owner(widget.businessId);
    final members = await _repo.members(widget.businessId);
    if (!mounted) return;
    _ownerName.text = owner?['name'] as String? ?? '';
    _ownerPhone.text = owner?['phone'] as String? ?? '';
    _ownerEmail.text = owner?['email'] as String? ?? '';
    setState(() { _members = members; _loading = false; });
  }

  Future<void> _saveOwner() async {
    setState(() => _saving = true);
    try {
      await _repo.saveOwner(
        businessId: widget.businessId,
        name: _ownerName.text,
        phone: _ownerPhone.text,
        email: _ownerEmail.text,
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('মালিকের তথ্য সংরক্ষণ হয়েছে')));
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('সংরক্ষণ হয়নি: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addMember() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final email = TextEditingController();
    String role = 'EMPLOYEE';
    final ok = await showDialog<bool>(context: context, builder: (context) =>
      StatefulBuilder(builder: (context, refresh) => AlertDialog(
        title: const Text('নতুন কর্মী যোগ করুন'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'নাম *')),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'মোবাইল')),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ইমেইল')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: role,
            decoration: const InputDecoration(labelText: 'পদ'),
            items: const [
              DropdownMenuItem(value: 'MANAGER', child: Text('Manager')),
              DropdownMenuItem(value: 'EMPLOYEE', child: Text('Employee')),
            ],
            onChanged: (v) { if (v != null) refresh(() => role = v); },
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('বাতিল')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('যোগ করুন')),
        ],
      )));
    if (ok == true) {
      try {
        await _repo.addMember(businessId: widget.businessId, name: name.text,
          role: role, phone: phone.text, email: email.text);
        await _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('যোগ করা যায়নি: $e')));
      }
    }
    name.dispose(); phone.dispose(); email.dispose();
  }

  Future<void> _deactivate(Map<String, Object?> member) async {
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('কর্মী নিষ্ক্রিয় করবেন?'),
      content: Text('${member['name']} আর এই ব্যবসার সক্রিয় সদস্য থাকবেন না।'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('না')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('নিষ্ক্রিয় করুন')),
      ],
    ));
    if (ok == true) {
      await _repo.deactivateMember(member['id'] as String, widget.businessId);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Owner ও Team Management')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _addMember, icon: const Icon(Icons.person_add_alt_1), label: const Text('কর্মী যোগ')),
    body: _loading ? const Center(child: CircularProgressIndicator()) :
      ListView(padding: const EdgeInsets.all(16), children: [
        Text(widget.businessName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Owner Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _ownerName, decoration: const InputDecoration(labelText: 'মালিকের নাম *')),
            TextField(controller: _ownerPhone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'মোবাইল নম্বর')),
            TextField(controller: _ownerEmail, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ইমেইল')),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: _saving ? null : _saveOwner,
              icon: const Icon(Icons.save_outlined), label: const Text('Owner Details সংরক্ষণ'))),
          ]))),
        const SizedBox(height: 16),
        Text('Manager ও Employee', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_members.isEmpty) const Card(child: Padding(
          padding: EdgeInsets.all(16), child: Text('এখনো Owner বা কর্মী যোগ করা হয়নি। প্রথমে Owner Details সংরক্ষণ করুন।'))),
        ..._members.map((m) => Card(child: ListTile(
          leading: CircleAvatar(child: Icon(m['role_code'] == 'OWNER' ? Icons.admin_panel_settings : m['role_code'] == 'MANAGER' ? Icons.manage_accounts : Icons.badge_outlined)),
          title: Text(m['name'] as String),
          subtitle: Text('${m['role_code']} • ${m['phone'] ?? 'মোবাইল দেওয়া হয়নি'}'),
          trailing: m['role_code'] == 'OWNER' ? const Icon(Icons.lock_outline) :
            IconButton(tooltip: 'নিষ্ক্রিয় করুন', icon: const Icon(Icons.person_off_outlined),
              onPressed: () => _deactivate(m)),
        ))),
        const SizedBox(height: 12),
        const Card(child: Padding(padding: EdgeInsets.all(12), child: Text(
          'গুরুত্বপূর্ণ: এই সংস্করণে Owner/Manager/Employee-এর তথ্য সংরক্ষণ ও তালিকা চালু হচ্ছে। আলাদা নিরাপদ Login, PIN এবং প্রতিটি কাজের permission enforcement পরের নিরাপত্তা ধাপে যুক্ত হবে। এখনো কর্মীদের অ্যাপ-লগইন চালু হয়েছে বলে ধরে নেবেন না.',
          style: TextStyle(height: 1.4)))),
      ]),
  );
}
