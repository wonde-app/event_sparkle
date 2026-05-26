import 'package:event_sparkle/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppButton primary renders label', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton.primary(
            label: 'Book now',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('Book now'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}
