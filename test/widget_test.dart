
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:udaan/main.dart';
import 'mock.dart'; // Import the mock setup

void main() {
  // Set up the mock Firebase authentication
  setupFirebaseAuthMocks();

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const MyApp(),
      ),
    );

    // Verify that the app title is displayed.
    expect(find.text('Udaan'), findsOneWidget);
  });
}
