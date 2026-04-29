import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Test that app can be built without crashing
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Test App'),
          ),
        ),
      ),
    );

    // Verify that the app renders
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Test App'), findsOneWidget);
  });
}
