import 'package:flutter_test/flutter_test.dart';

import 'package:iotdev/main.dart';

void main() {
  testWidgets('app shows architecture demo', (WidgetTester tester) async {
    await tester.pumpWidget(const Main());

    expect(find.text('IoT Energy Control Demo'), findsOneWidget);
    expect(find.text('Architecture'), findsOneWidget);
    expect(find.text('Wiring'), findsOneWidget);
    expect(find.text('Modules'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
