import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/firebase_service.dart';
import '../models/chat_user.dart';

// Ye stream provider asali Firebase Firestore se online users ki list laata hai.
final firebaseContactsProvider = StreamProvider<List<ChatUser>>((ref) {
  final firebaseService = FirebaseService();
  return firebaseService.getOnlineUsers();
});
