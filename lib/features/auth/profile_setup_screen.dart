import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../models/chat_user.dart';
import '../../core/network/firebase_service.dart';

// Login hone k bad pehli dfa naam aur photo set karne wali screen.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  void _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    // Current logged in user nikalna.
    final currentUser = ref.read(authServiceProvider).currentUser;
    if (currentUser != null) {
      final chatUser = ChatUser(
        id: currentUser.uid,
        name: name,
        profilePicUrl: null, // Bad me camera/gallery add ho sakti ha.
      );

      // Firestore me profile save karna.
      await FirebaseService().saveMyProfile(chatUser);
      
      // Save hone k baad chats par chaly jao.
      if (mounted) context.go('/chats');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Profile info", style: TextStyle(color: Color(0xFF006A4E), fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              "Please provide your name and an optional profile photo",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            // Photo wala ghera
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 30),
            // Naam likhne ki field
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: "Type your name here",
                hintStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF006A4E), width: 2)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF006A4E), width: 2)),
              ),
            ),
            const Spacer(),
            _isLoading 
              ? const CircularProgressIndicator(color: Color(0xFF006A4E))
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006A4E),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: _saveProfile,
                  child: const Text("NEXT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
