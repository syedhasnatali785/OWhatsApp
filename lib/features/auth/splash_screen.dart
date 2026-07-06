import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';

// Splash Screen jo app start hote hi load hogi aur auth checking karegi.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      await Future.delayed(const Duration(milliseconds: 1500));
      _runAuthCheck();
    } else {
      // In widget tests, execute after build to avoid setState() warnings, without registering pending timers.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runAuthCheck();
      });
    }
  }

  Future<void> _runAuthCheck() async {
    if (!mounted) return;

    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) {
      // User login nahi hai -> Welcome screen pe bhejo.
      context.go('/welcome');
    } else {
      // User login hai -> Firestore check karo k profile bani hui hai ya nahi.
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (!mounted) return;
        if (doc.exists) {
          // Profile exists -> Chats list pe bhejo.
          context.go('/chats');
        } else {
          // Profile does not exist -> Profile Setup pe bhejo.
          context.go('/profile_setup');
        }
      } catch (e) {
        // Fallback: Agar Firestore error aaye to chats pe bhej do.
        if (!mounted) return;
        context.go('/chats');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF006A4E), // WhatsApp Green
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Glassmorphic circle k andr chat icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
              ),
              child: const Icon(
                Icons.chat_bubble_rounded,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "OWhatsApp",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Premium Secure Chat",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
