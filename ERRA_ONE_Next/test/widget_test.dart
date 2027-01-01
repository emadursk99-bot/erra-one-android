import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:app/core/database/app_database.dart';
import 'package:app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('ERRA ONE shows workspace dashboard', (tester) async {
    // Complete plugin-backed SQLite setup outside the fake-async widget clock.
    await tester.runAsync(() async {
      await AppDatabase.instance.database;
    });

    await tester.pumpWidget(const ErraOneApp());
    await tester.pump();

    expect(find.text('ERRA ONE'), findsOneWidget);
    expect(find.text('আপনার ব্যবসা নির্বাচন করুন'), findsOneWidget);
    expect(find.text('ERRA MOTOR'), findsOneWidget);
  });
}
