import 'package:flutter_test/flutter_test.dart';

import 'package:sms_forward/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmsForwardApp());
    expect(find.text('短信转发'), findsOneWidget);
  });
}
