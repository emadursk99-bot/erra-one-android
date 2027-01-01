import 'package:flutter_test/flutter_test.dart';
import 'package:app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ERRA ONE app shell renders', (tester) async {
    await tester.pumpWidget(const ErraOneApp());
    expect(find.text('ERRA ONE'), findsOneWidget);
  });
}
