import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('ERRA ONE app shell renders', (tester) async {
    await tester.pumpWidget(const ErraOneApp());
    expect(find.text('ERRA ONE'), findsOneWidget);
  });
}
