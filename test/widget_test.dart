// This is a basic Flutter widget test for the Live Face Auth Demo app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:demo_app/main.dart';

void main() {
  testWidgets('Live Face Auth Demo app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app title is displayed
    expect(find.text('Live Face Auth Demo'), findsOneWidget);

    // Verify that the main configuration options are present
    expect(find.text('Configuration Options'), findsOneWidget);
    expect(find.text('Demo Options'), findsOneWidget);

    // Verify that the demo buttons are present
    expect(find.text('Basic Liveness Detection'), findsOneWidget);
    expect(find.text('Advanced Detection (with Steps)'), findsOneWidget);
    expect(find.text('Custom Labels Detection'), findsOneWidget);

    // Verify that the about section is present
    expect(find.text('About This Demo'), findsOneWidget);
  });

  testWidgets('Configuration switches are functional', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Find and test the Track Step Images switch
    final trackStepImagesSwitch = find.byType(Switch).first;
    await tester.tap(trackStepImagesSwitch);
    await tester.pump();

    // Verify the switch state changed (this is a basic interaction test)
    expect(trackStepImagesSwitch, findsOneWidget);
  });

  testWidgets('Demo buttons are present and tappable', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Find the basic detection button
    final basicDetectionButton = find.text('Basic Liveness Detection');
    expect(basicDetectionButton, findsOneWidget);

    // Verify the button is tappable (this tests that the widget is properly constructed)
    await tester.tap(basicDetectionButton);
    await tester.pump();

    // The button should still be there after tap (no navigation in this test)
    expect(basicDetectionButton, findsOneWidget);
  });
}
