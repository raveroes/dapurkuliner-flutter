import 'package:flutter_test/flutter_test.dart';
import 'package:dapurkuliner/main.dart';

void main() {
  testWidgets('DapurKulinerApp boots to Auth screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DapurKulinerApp());

    // Verify that the title and login elements exist
    expect(find.text('DAPUR KULINER'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Mode Tamu'), findsOneWidget);
  });
}
