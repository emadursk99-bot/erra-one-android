import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class TeamRepository {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<Map<String, Object?>?> owner(String businessId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT u.*, m.role_code FROM users u
      JOIN memberships m ON m.user_id = u.id
      WHERE m.business_id = ? AND m.role_code = 'OWNER' AND m.active = 1
      LIMIT 1
    ''', [businessId]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> members(String businessId) async {
    final db = await _db;
    return db.rawQuery('''
      SELECT u.id, u.name, u.phone, u.email, m.role_code, m.active
      FROM users u JOIN memberships m ON m.user_id = u.id
      WHERE m.business_id = ? AND m.active = 1
      ORDER BY CASE m.role_code WHEN 'OWNER' THEN 0 WHEN 'MANAGER' THEN 1 ELSE 2 END, u.name
    ''', [businessId]);
  }

  Future<void> saveOwner({
    required String businessId,
    required String name,
    String? phone,
    String? email,
  }) async {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError('মালিকের নাম লিখুন');
    final db = await _db;
    await db.transaction((txn) async {
      final existing = await txn.rawQuery('''
        SELECT u.id FROM users u JOIN memberships m ON m.user_id = u.id
        WHERE m.business_id = ? AND m.role_code = 'OWNER' LIMIT 1
      ''', [businessId]);
      final now = DateTime.now().toUtc().toIso8601String();
      if (existing.isEmpty) {
        final id = _id('usr');
        await txn.insert('users', {
          'id': id, 'name': clean, 'phone': _emptyNull(phone),
          'email': _emptyNull(email), 'active': 1, 'created_at': now,
        });
        await txn.insert('memberships', {
          'id': _id('mem'), 'business_id': businessId, 'user_id': id,
          'role_code': 'OWNER', 'active': 1,
        });
      } else {
        await txn.update('users', {
          'name': clean, 'phone': _emptyNull(phone), 'email': _emptyNull(email),
        }, where: 'id = ?', whereArgs: [existing.first['id']]);
      }
    });
  }

  Future<void> addMember({
    required String businessId,
    required String name,
    required String role,
    String? phone,
    String? email,
  }) async {
    if (!const {'MANAGER', 'EMPLOYEE'}.contains(role)) {
      throw ArgumentError('শুধু Manager অথবা Employee যোগ করা যাবে');
    }
    if (name.trim().isEmpty) throw ArgumentError('নাম লিখুন');
    final db = await _db;
    await db.transaction((txn) async {
      final id = _id('usr');
      await txn.insert('users', {
        'id': id, 'name': name.trim(), 'phone': _emptyNull(phone),
        'email': _emptyNull(email), 'active': 1,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
      await txn.insert('memberships', {
        'id': _id('mem'), 'business_id': businessId, 'user_id': id,
        'role_code': role, 'active': 1,
      });
    });
  }

  Future<void> deactivateMember(String userId, String businessId) async {
    final db = await _db;
    await db.update('memberships', {'active': 0},
      where: 'user_id = ? AND business_id = ? AND role_code != ?',
      whereArgs: [userId, businessId, 'OWNER']);
  }

  String? _emptyNull(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();

  String _id(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
}
