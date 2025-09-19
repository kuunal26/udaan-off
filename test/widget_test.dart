import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:udaan/main.dart';
import 'package:udaan/screens/login_screen.dart';
import 'package:udaan/screens/home_screen.dart';

// From: https://github.com/firebase/flutterfire/blob/master/packages/firebase_auth/firebase_auth/test/mock.dart
void setupFirebaseAuthMocks([Callback? customHandlers]) {
  TestWidgetsFlutterBinding.ensureInitialized();

  setupFirebaseCoreMocks();
}

typedef Callback = void Function(MethodCall call);

void setupFirebaseCoreMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();
  MethodChannelFirebase.channel.setMockMethodCallHandler((call) async {
    if (call.method == 'Firebase#initializeApp') {
      return [
        {
          'name': '[DEFAULT]',
          'options': {
            'apiKey': 'mock_api_key',
            'appId': 'mock_app_id',
            'messagingSenderId': 'mock_messaging_sender_id',
            'projectId': 'mock_project_id',
          },
          'pluginConstants': {},
        }
      ];
    }
    return null;
  });
}


Future<T> neverEndingFuture<T>() async {
  // This future never completes.
  await Future.delayed(const Duration(minutes: 5));
  throw AppExc('5 minute timeout exceeded');
}

class AppExc with Exception {
  final String message;
  AppExc(this.message);
}

void main() {
  setupFirebaseAuthMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });

  testWidgets('App shows LoginScreen when user is not logged in', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Since we are not logged in during the test, we expect to see the LoginScreen.
    expect(find.byType(LoginScreen), findsOneWidget);

    // We should not see the HomeScreen.
    expect(find.byType(HomeScreen), findsNothing);
  });
}
