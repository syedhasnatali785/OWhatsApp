import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/chat_user.dart';
import '../../models/chat_message.dart';

// FirebaseService online users aur internet real-time chat sync ke liye hai.
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Firestore se real-time online users nikalne ka stream.
  Stream<List<ChatUser>> getOnlineUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ChatUser.fromMap(doc.data());
      }).toList();
    });
  }

  // Apni profile ko Firebase me save/update karna.
  Future<void> saveMyProfile(ChatUser user) async {
    await _firestore.collection('users').doc(user.id).set(user.toMap());
  }

  // --- Real-time Chatting via Firestore ---

  // 1. Message send karna
  Future<void> sendFirestoreMessage(String chatId, ChatMessage message) async {
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(message.id)
        .set(message.toMap());
  }

  // 2. Real-time messages stream listen karna
  Stream<List<ChatMessage>> getFirestoreMessagesStream(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessage.fromMap(doc.data())).toList();
    });
  }

  // 3. Typing status set karna
  Future<void> setTypingStatus(String chatId, String userId, bool isTyping) async {
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('typing')
        .doc(userId)
        .set({'isTyping': isTyping});
  }

  // 4. Peer ki typing status listen karna
  Stream<bool> getTypingStatusStream(String chatId, String peerId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('typing')
        .doc(peerId)
        .snapshots()
        .map((snapshot) => snapshot.data()?['isTyping'] ?? false);
  }

  // --- Contact Matching ---

  // Diye gaye phone numbers ki list ko database se match kar k registered users return karna.
  Future<List<ChatUser>> getMatchedContacts(List<String> phoneNumbers) async {
    if (phoneNumbers.isEmpty) return [];
    
    // Chunking to handle Firestore limit of 10 in 'whereIn'
    List<ChatUser> matched = [];
    for (var i = 0; i < phoneNumbers.length; i += 10) {
      final end = (i + 10 < phoneNumbers.length) ? i + 10 : phoneNumbers.length;
      final chunk = phoneNumbers.sublist(i, end);
      
      final querySnapshot = await _firestore
          .collection('users')
          .where('phoneNumber', whereIn: chunk)
          .get();

      matched.addAll(querySnapshot.docs.map((doc) => ChatUser.fromMap(doc.data())));
    }
    return matched;
  }
}
