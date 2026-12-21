import 'package:flutter_test/flutter_test.dart';
import 'package:rar_event_app/main.dart';

void main() {
testWidgets('RarEventApp renders', (WidgetTester tester) async {
await tester.pumpWidget(const RarEventApp());
expect(find.text('R.A.R PRODUCTION'), findsOneWidget);
});
}
