// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ffms_final1/main.dart'; // make sure this path matches your project structure

void main() {
  testWidgets('Basic widget flow test', (WidgetTester tester) async {
    // Build the app and trigger a frame
    await tester.pumpWidget(const MyApp());

    // Check that the LoginScreen is shown initially (assuming user is not logged in)
    expect(find.text('Login'), findsOneWidget);

    // Example: find buttons or fields on LoginScreen
    expect(find.byType(TextFormField), findsNWidgets(2)); // username & password
    expect(find.byType(ElevatedButton), findsOneWidget);

    // Simulate tapping login button (you can extend this with mock auth)
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump(); // trigger frame after tap

    // You can add more widget interactions here to trace navigation flow
    // For example, check if DashboardScreen or other screens appear
    // expect(find.text('Dashboard'), findsOneWidget);
  });
}
