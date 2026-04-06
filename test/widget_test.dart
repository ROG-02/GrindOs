import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grindos/app.dart';

void main() {
  testWidgets('App boots and renders MaterialApp router', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GrindOSApp(),
      ),
    );

    await tester.pump();
    expect(find.byType(GrindOSApp), findsOneWidget);
  });
}
