import 'package:flutter/material.dart';
import '../../core/database/app_database.dart';
import '../records/records_screen.dart';
import '../purchases/purchase_screen.dart';
import '../team/team_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _business = 'erra-motor';
  List<Map<String, Object?>> _businesses = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBusinesses();
  }

  Future<void> _loadBusinesses() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('businesses', where: 'active = 1', orderBy: 'name');
    if (!mounted) return;
    setState(() {
      _businesses = rows;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = _businesses.where((b) => b['id'] == _business).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ERRA ONE', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'সেটিংস',
            onPressed: _openTeamSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBusinesses,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('আপনার ব্যবসা নির্বাচন করুন',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _business,
                    decoration: const InputDecoration(
                      labelText: 'Business Workspace',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    items: _businesses.map((b) => DropdownMenuItem(
                      value: b['id'] as String,
                      child: Text(b['name'] as String),
                    )).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _business = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(current?['name'] as String? ?? 'ERRA ONE',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('আপনার ব্যবসার কাজ এক জায়গায় পরিচালনা করুন।'),
                        const SizedBox(height: 12),
                        const Row(children: [
                          Icon(Icons.cloud_off_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Offline database প্রস্তুত'),
                        ]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('মূল বিভাগ', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: [
                      _ModuleTile(icon: Icons.inventory_2_outlined, title: 'পণ্য ও স্টক', onTap: _openRecords),
                      const _ModuleTile(icon: Icons.shopping_cart_outlined, title: 'বিক্রয়'),
                      _ModuleTile(icon: Icons.shopping_bag_outlined, title: 'ক্রয়', onTap: _openPurchases),
                      _ModuleTile(icon: Icons.people_outline, title: 'কাস্টমার', onTap: _openRecords),
                      const _ModuleTile(icon: Icons.account_balance_wallet_outlined, title: 'হিসাব'),
                      const _ModuleTile(icon: Icons.assessment_outlined, title: 'রিপোর্ট'),
                      _ModuleTile(icon: Icons.groups_outlined, title: 'Owner / Team', onTap: _openTeamSettings),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'প্রাথমিক ভিত্তি: এই সংস্করণে ব্যবসা নির্বাচন ও স্থানীয় ডেটাবেস চালু হয়েছে। '
                    'Login, role enforcement, cloud sync এবং লেনদেনের মডিউল এখনো যুক্ত হয়নি।',
                    style: TextStyle(color: Colors.black54, height: 1.4),
                  ),
                ],
              ),
            ),
    );
  }

  void _openTeamSettings() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => TeamSettingsScreen(
      businessId: _business,
      businessName: _businesses.where((b) => b['id'] == _business).firstOrNull?['name'] as String? ?? 'ERRA ONE',
    )));
  }

  void _openPurchases() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PurchaseScreen(businessId: _business)));
  }

  void _openRecords() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecordsScreen(
      businessId: _business,
      businessName: _businesses.where((b) => b['id'] == _business).firstOrNull?['name'] as String? ?? 'ERRA ONE',
    )));
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.icon, required this.title, this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap ?? () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title বিভাগ পরবর্তী ধাপে তৈরি হবে')),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 27, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );
}
