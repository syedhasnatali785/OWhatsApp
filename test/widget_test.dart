import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:owhatsapp/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:owhatsapp/providers/auth_provider.dart';
import 'package:owhatsapp/core/network/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:owhatsapp/features/auth/splash_screen.dart';
import 'package:owhatsapp/features/auth/welcome_screen.dart';

// Mock class to override AuthService during widget testing.
class MockAuthService implements AuthService {
  @override
  Stream<User?> get authStateChanges => Stream.value(null);

  @override
  User? get currentUser => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<UserCredential> signUpWithEmail({required String email, required String password}) async {
    throw UnimplementedError();
  }

  @override
  Future<UserCredential> signInWithEmail({required String email, required String password}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(FirebaseAuthException e) verificationFailed
  }) async {}

  @override
  Future<UserCredential> verifyOTP({required String verificationId, required String smsCode}) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Create a simplified GoRouter for testing to bypass redirect loops during build phases.
    final mockRouter = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
        GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      ],
    );

    // Build our app with provider overrides.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(MockAuthService()),
          authStateProvider.overrideWith((ref) => Stream.value(null)),
          routerProvider.overrideWithValue(mockRouter),
        ],
        child: const OWhatsAppApp(),
      ),
    );

    // Verify that the app loads properly without crashes.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
