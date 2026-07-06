import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

// SMS code daalne wali screen.
class OtpScreen extends ConsumerStatefulWidget {
  final String verificationId; // Pichli screen se aya hua ID.
  const OtpScreen({super.key, required this.verificationId});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;

  void _verifyCode() async {
    final code = _otpController.text.trim();
    if (code.length < 6) return;

    setState(() => _isLoading = true);

    try {
      // Firebase se match kar rahay hain k OTP theek hai ya nai.
      await ref.read(authServiceProvider).verifyOTP(
        verificationId: widget.verificationId,
        smsCode: code,
      );
      // Agar theek ho to profile setup pe bhej do.
      if (!mounted) return;
      context.go('/profile_setup');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid code. Please try again.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Verify phone number", style: TextStyle(color: Color(0xFF006A4E), fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              "Waiting to automatically detect an SMS sent to your number. Wrong number?",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            // OTP dalne ki jagah
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: const TextStyle(fontSize: 32, letterSpacing: 8),
              decoration: const InputDecoration(
                hintText: "--- ---",
                counterText: "",
                hintStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF006A4E), width: 2)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF006A4E), width: 2)),
              ),
              onChanged: (val) {
                // Jese hi 6 number pooray hon, khud ba khud verify kar lo.
                if (val.length == 6) {
                  _verifyCode();
                }
              },
            ),
            const Spacer(),
            if (_isLoading) const CircularProgressIndicator(color: Color(0xFF006A4E)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
