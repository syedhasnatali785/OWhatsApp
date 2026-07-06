import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Pehli screen jo WhatsApp open hotay hi aati hai.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              "Welcome to OWhatsApp",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF006A4E),
              ),
            ),
            const Spacer(),
            // Naram sa illustration ya icon (Premium glass feel).
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.green.shade100.withOpacity(0.5),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.green.withOpacity(0.1), blurRadius: 40, spreadRadius: 10),
                ],
              ),
              child: const Icon(Icons.chat_rounded, size: 120, color: Color(0xFF006A4E)),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Read our Privacy Policy. Tap \"Agree and continue\" to accept the Terms of Service.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, height: 1.5),
              ),
            ),
            const SizedBox(height: 24),
            // Agree and continue ka button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006A4E),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  onPressed: () {
                    // Yahan se login screen par jayenge.
                    context.push('/login');
                  },
                  child: const Text("AGREE AND CONTINUE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
