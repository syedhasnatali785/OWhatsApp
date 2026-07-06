import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

// AuthService Firebase k login aur logout ka saara background logic chalata hai.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream jo hamesha check krti rehti ha k user logged in hai ya logged out.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // 1. Email aur Password se naya account banana (Primary registration).
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // 2. Email aur Password se login karna.
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // 1. Phone number verify karne k liye SMS bhejna.
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(FirebaseAuthException e) verificationFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Agar automatically verify ho jaye (Android me aksar hota hai).
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: verificationFailed,
      codeSent: (String verificationId, int? resendToken) {
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  // 2. Jo SMS code aya usse check karna aur login karna.
  Future<UserCredential> verifyOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  // 3. Logout ka option (agar Settings me dena ho).
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
