import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/auth_service.dart';

// authService ka global provider takay puri app me ise use kiya ja sakay.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Ye provider track karta hai k user is waqt app me login hai ya nahi.
// Is se app ka "Persistent Session" chalta hai (yani app bar bar login nai mangegi).
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});
