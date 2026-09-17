import 'package:flutter_test/flutter_test.dart';
import 'package:webs_mobile/app/app.dart';

void main() {
  testWidgets('Webs app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const WebsApp());

    await tester.pumpAndSettle();

    expect(find.byType(WebsApp), findsOneWidget);
  });
}

