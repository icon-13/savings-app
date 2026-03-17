import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savings_app/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(SavingsApp());

    // Verify the welcome text appears.
    expect(find.text('Welcome to SavingsApp'), findsOneWidget);
  });
}
