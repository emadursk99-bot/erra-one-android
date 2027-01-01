import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  testWidgets('ERRA ONE shows workspace dashboard', (tester) async {
    await tester.pumpWidget(const ErraOneApp());
    expect(find.text('ERRA ONE'), findsOneWidget);

    // SQLite FFI initialization uses real asynchronous work; let it finish
    // before pumping the completed dashboard into the widget tree.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('আপনার ব্যবসা নির্বাচন করুন'), findsOneWidget);
    expect(find.text('ERRA MOTOR'), findsOneWidget);
  });
}
