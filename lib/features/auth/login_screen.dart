import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../models/chat_user.dart';
import '../../core/network/firebase_service.dart';

// Unified Auth Screen: Email (Primary) & Phone (Secondary)
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Auth Modes
  bool _isPhoneMode = false; // Toggle to switch to Phone verification
  bool _isSignUpMode = false; // Toggle between Login and Register for Email

  // Form Fields Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isLoading = false;

  // 1. Email Sign Up (Registration - Primary)
  void _emailRegister() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty) {
      _showSnackbar("Please fill all fields!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userCred = await ref.read(authServiceProvider).signUpWithEmail(
        email: email,
        password: password,
      );

      final uid = userCred.user!.uid;

      // Save user to Firestore users collection
      final chatUser = ChatUser(
        id: uid,
        name: name,
        profilePicUrl: null,
        phoneNumber: phone,
        email: email,
      );

      await FirebaseService().saveMyProfile(chatUser);

      if (mounted) {
        _showSnackbar("Registration Successful!");
        context.go('/chats');
      }
    } catch (e) {
      _showSnackbar("Error: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 2. Email Login
  void _emailLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackbar("Please fill all fields!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(authServiceProvider).signInWithEmail(
        email: email,
        password: password,
      );
      if (mounted) {
        context.go('/chats');
      }
    } catch (e) {
      _showSnackbar("Error: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 3. Phone Sign In (SMS Verification - Secondary)
  void _phoneVerify() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnackbar("Please enter phone number!");
      return;
    }

    setState(() => _isLoading = true);

    ref.read(authServiceProvider).verifyPhoneNumber(
      phoneNumber: phone,
      codeSent: (verificationId) {
        setState(() => _isLoading = false);
        context.push('/otp', extra: verificationId);
      },
      verificationFailed: (error) {
        setState(() => _isLoading = false);
        _showSnackbar(error.message ?? "Phone verification failed");
      },
    );
  }

  void _showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _isPhoneMode 
              ? "Phone Authentication" 
              : (_isSignUpMode ? "Create Account" : "Welcome Back"),
          style: const TextStyle(color: Color(0xFF006A4E), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            // Premium App Logo
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF006A4E).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_person, size: 64, color: Color(0xFF006A4E)),
              ),
            ),
            const SizedBox(height: 30),

            if (!_isPhoneMode) ...[
              // Email / Password Form
              if (_isSignUpMode) ...[
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Full Name",
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email Address",
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              if (_isSignUpMode) ...[
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Phone Number",
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                    hintText: "+923001234567",
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Actions for Email Mode
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF006A4E)))
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006A4E),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isSignUpMode ? _emailRegister : _emailLogin,
                      child: Text(
                        _isSignUpMode ? "SIGN UP" : "LOG IN",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),

              const SizedBox(height: 16),
              // Register/Login toggle link
              TextButton(
                onPressed: () {
                  setState(() {
                    _isSignUpMode = !_isSignUpMode;
                  });
                },
                child: Text(
                  _isSignUpMode 
                      ? "Already have an account? Log In" 
                      : "Don't have an account? Sign Up",
                  style: const TextStyle(color: Color(0xFF006A4E)),
                ),
              ),
            ] else ...[
              // Phone Mode (Secondary verification)
              const Text(
                "Verify your phone number to proceed with secondary verification.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                  hintText: "+923001234567",
                ),
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF006A4E)))
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006A4E),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _phoneVerify,
                      child: const Text(
                        "VERIFY PHONE",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
            ],

            const Divider(height: 40),
            // Switch between modes button
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: Color(0xFF006A4E)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                setState(() {
                  _isPhoneMode = !_isPhoneMode;
                });
              },
              icon: Icon(
                _isPhoneMode ? Icons.email : Icons.phone_android,
                color: const Color(0xFF006A4E),
              ),
              label: Text(
                _isPhoneMode ? "Use Email Authentication" : "Use Phone Verification instead",
                style: const TextStyle(color: Color(0xFF006A4E)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
