import 'package:flutter_test/flutter_test.dart';
import 'package:pingwise/main.dart';
import 'package:pingwise/screens/home_screen.dart';

void main() {
  testWidgets('PingwiseApp navigation smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PingwiseApp());
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('PINGWISE'), findsOneWidget);
  });
}
