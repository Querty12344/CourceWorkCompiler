// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:couce_compiler/main.dart';

void main() {
  testWidgets('Course Paper Compiler app test', (WidgetTester tester) async {
    // Set a larger screen size for testing
    await tester.binding.setSurfaceSize(const Size(800, 1200));

    // Build our app and trigger a frame.
    await tester.pumpWidget(const CoursePaperCompilerApp());

    // Verify that the app title is displayed.
    expect(find.text('Course Paper Compiler'), findsOneWidget);
    expect(find.text('BSUIR Course Paper Compiler'), findsOneWidget);

    // Verify that the main UI elements are present.
    expect(find.text('Markup Text'), findsOneWidget);
    expect(find.text('Compile Document'), findsOneWidget);
    expect(find.text('Sample'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);

    // Reset surface size
    await tester.binding.setSurfaceSize(null);
  });
}
